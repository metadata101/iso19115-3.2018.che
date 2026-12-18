<?xml version="1.0" encoding="UTF-8"?>
<!-- eCH-0271-XTF → ISO 19115-3:2018 CHE: CHE_MD_Metadata root mapping
     Handles root metadata element: identifiers, contacts, scopes, standards
     XSLT 2.0, Saxon HE 9.1+ compatible -->
<xsl:stylesheet version="2.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:ili="http://www.interlis.ch/xtf/2.4/INTERLIS"
  xmlns:eCH0271="http://www.interlis.ch/xtf/2.4/eCH0271"
  xmlns:f271="urn:ech0271-functions"
  xmlns:cat="http://standards.iso.org/iso/19115/-3/cat/1.0"
  xmlns:cit="http://standards.iso.org/iso/19115/-3/cit/2.0"
  xmlns:che="http://geocat.ch/che"
  xmlns:gcx="http://standards.iso.org/iso/19115/-3/gcx/1.0"
  xmlns:gco="http://standards.iso.org/iso/19115/-3/gco/1.0"
  xmlns:gex="http://standards.iso.org/iso/19115/-3/gex/1.0"
  xmlns:gfc="http://standards.iso.org/iso/19110/gfc/1.1"
  xmlns:gml="http://www.opengis.net/gml/3.2"
  xmlns:lan="http://standards.iso.org/iso/19115/-3/lan/1.0"
  xmlns:mcc="http://standards.iso.org/iso/19115/-3/mcc/1.0"
  xmlns:mco="http://standards.iso.org/iso/19115/-3/mco/1.0"
  xmlns:mdb="http://standards.iso.org/iso/19115/-3/mdb/2.0"
  xmlns:mmi="http://standards.iso.org/iso/19115/-3/mmi/1.0"
  xmlns:mrd="http://standards.iso.org/iso/19115/-3/mrd/1.0"
  xmlns:mri="http://standards.iso.org/iso/19115/-3/mri/1.0"
  xmlns:mrs="http://standards.iso.org/iso/19115/-3/mrs/1.0"
  xmlns:mas="http://standards.iso.org/iso/19115/-3/mas/1.0"
  xmlns:xlink="http://www.w3.org/1999/xlink"
  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
  xmlns:Localisation_V2="http://www.interlis.ch/xtf/2.4/Localisation_V2"
  xmlns:LocalisationCH_V2="http://www.interlis.ch/xtf/2.4/LocalisationCH_V2"
  exclude-result-prefixes="#all">

  <!-- ================================================================
       CHE_MD_Metadata root processor
       Maps eCH0271:CHE_MD_Metadata to ISO 19115-3:2018 che:CHE_MD_Metadata
       
       Input structure handling:
       - metadataIdentifier: ili:ref reference → resolves via key()
       - defaultLocale: contains PT_Locale child element
       - metadataScope: MD_MetadatametadataScope association object → resolves via key()
       - contact: ili:ref reference → resolves via key()
       - dateInfo: contains CI_Date child element
       - standardUsedBymetadataStandard: ili:ref reference
       - referenceSystemInfo: ili:ref reference
       - identificationInfo: ili:ref reference
       - distributionInfo: ili:ref reference
       - legislationInformation: ili:ref reference
       ================================================================ -->
  <xsl:import href="../../ISO19139/utility/create19115-3Namespaces.xsl"/>
  <xsl:template match="eCH0271:CHE_MD_Metadata" mode="md-metadata">
    <xsl:variable name="mdTID" select="@ili:tid"/>
    <che:CHE_MD_Metadata gco:isoType="mdb:MD_Metadata">
      <xsl:call-template name="add-iso19115-3.2018-namespaces"/>
      <!-- metadata identifier (ili:ref reference) -->
      <xsl:apply-templates select="eCH0271:metadataIdentifier[@ili:ref]" mode="identifier"/>

      <!-- default locale (inline PT_Locale child) -->
      <xsl:if test="eCH0271:defaultLocale">
        <xsl:apply-templates select="eCH0271:defaultLocale/eCH0271:PT_Locale" mode="locale"/>
      </xsl:if>

      <!-- Metadata scope: MD_MetadatametadataScope association object
           pointing to this metadata -->
      <xsl:variable name="scopeAssoc"
        select="/ili:transfer/ili:datasection/eCH0271:eCH0271/eCH0271:MD_MetadatametadataScope
                [eCH0271:MD_Metadata/@ili:ref = $mdTID]"/>
      <xsl:apply-templates
        select="key('byTID', $scopeAssoc/eCH0271:metadataScope/@ili:ref)/self::eCH0271:MD_MetadataScope"
        mode="metadata-scope"/>

      <!-- Metadata contact -->
      <xsl:for-each select="f271:related(., 'CI_Responsibility', 'contact')">
        <mdb:contact>
          <xsl:apply-templates select="." mode="responsibility"/>
        </mdb:contact>
      </xsl:for-each>

      <!-- Metadata date info (inline CI_Date child) -->
      <xsl:apply-templates select="eCH0271:dateInfo/eCH0271:CI_Date" mode="date-info"/>

      <!-- Metadata standard citation -->
      <xsl:apply-templates
        select="f271:related(., 'CI_Citation', ('metadataStandard', 'standardUsedBymetadataStandard'), 'standardUsedBy')"
        mode="metadata-standard"/>

      <!-- other locales (multilingual support) -->
      <xsl:for-each select="eCH0271:otherLocale/eCH0271:PT_Locale">
        <mdb:otherLocale>
          <xsl:apply-templates select="." mode="other-locale"/>
        </mdb:otherLocale>
      </xsl:for-each>

      <!-- uuid of the record, from its metadata identifier (empty if none) -->
      <xsl:variable name="mdUuid"
        select="f271:identifier-code(f271:related(., 'MD_Identifier', 'metadataIdentifier')[1])"/>
      <!-- default language of the record, as a GeoNetwork code (empty without default locale) -->
      <xsl:variable name="mdLanguage" select="f271:iso639-2(f271:md-language(.))"/>
      <!-- metadata linkage (reference to this metadata record online), only with a uuid
           and a default language; otherwise update-fixed-info creates the permalink -->
      <xsl:if test="$mdUuid != '' and $mdLanguage != ''">
        <mdb:metadataLinkage>
          <cit:CI_OnlineResource>
            <cit:linkage>
              <gco:CharacterString>
                <xsl:value-of select="concat('http://geocat.ch/geonetwork/srv/', $mdLanguage, '/catalog.search#/metadata/', $mdUuid)"/>
              </gco:CharacterString>
            </cit:linkage>
            <cit:function>
              <cit:CI_OnLineFunctionCode codeList="{$CL}CI_OnLineFunctionCode" codeListValue="information">information</cit:CI_OnLineFunctionCode>
            </cit:function>
          </cit:CI_OnlineResource>
        </mdb:metadataLinkage>
      </xsl:if>

      <!-- Reference system info: referenceSystemInfoMD_Metadata association
           object pointing to this metadata -->
      <xsl:variable name="refSysAssoc"
        select="/ili:transfer/ili:datasection/eCH0271:eCH0271/eCH0271:referenceSystemInfoMD_Metadata
                [eCH0271:MD_Metadata/@ili:ref = $mdTID]"/>
      <xsl:apply-templates
        select="key('byTID', $refSysAssoc/eCH0271:referenceSystemInfo/@ili:ref)/self::eCH0271:MD_ReferenceSystem"
        mode="reference-system"/>

      <!-- Data identification: CHE_MD_DataIdentification or SV_ServiceIdentification
           references this metadata (embedded association) -->
      <xsl:apply-templates
        select="/ili:transfer/ili:datasection/eCH0271:eCH0271/(eCH0271:CHE_MD_DataIdentification | eCH0271:SV_ServiceIdentification)
                [eCH0271:MD_Metadata/@ili:ref = $mdTID]"
        mode="data-id"/>

      <!-- Content info: feature catalogue descriptions -->
      <xsl:apply-templates
        select="f271:related(., 'MD_FeatureCatalogueDescription', 'contentInfo', 'MD_Metadata')"
        mode="feature-catalogue"/>

      <!-- Distribution info -->
      <xsl:apply-templates
        select="f271:related(., 'MD_Distribution', 'distributionInfo', 'MD_Metadata')"
        mode="distribution"/>

      <!-- Data quality: the DQ_DataQuality references its MD_Metadata -->
      <xsl:apply-templates
        select="f271:related(., 'DQ_DataQuality', 'dataQualityInfo', 'MD_Metadata')"
        mode="data-quality"/>

      <!-- Resource lineage -->
      <xsl:apply-templates select="f271:related(., 'LI_Lineage', 'resourceLineage', 'MD_Metadata')" mode="lineage"/>

      <!-- Application schema information: applicationSchemaInfoMD_Metadata association;
           its name CI_Citation references the MD_ApplicationSchemaInformation -->
      <xsl:for-each select="f271:related(., 'MD_ApplicationSchemaInformation', 'applicationSchemaInfo', 'MD_Metadata')">
        <mdb:applicationSchemaInfo>
          <mas:MD_ApplicationSchemaInformation>
            <!-- name is mandatory in ISO -->
            <xsl:variable name="nameCitation" select="f271:related(., 'CI_Citation', 'name', 'MD_ApplicationSchemaInformation')[1]"/>
            <xsl:choose>
              <xsl:when test="$nameCitation">
                <mas:name>
                  <xsl:apply-templates select="$nameCitation" mode="citation"/>
                </mas:name>
              </xsl:when>
              <xsl:otherwise>
                <mas:name gco:nilReason="missing"/>
              </xsl:otherwise>
            </xsl:choose>
            <mas:schemaLanguage>
              <gco:CharacterString>
                <xsl:value-of select="normalize-space(eCH0271:schemaLanguage)"/>
              </gco:CharacterString>
            </mas:schemaLanguage>
            <mas:constraintLanguage>
              <gco:CharacterString>
                <xsl:value-of select="normalize-space(eCH0271:constraintLanguage)"/>
              </gco:CharacterString>
            </mas:constraintLanguage>
          </mas:MD_ApplicationSchemaInformation>
        </mdb:applicationSchemaInfo>
      </xsl:for-each>

      <!-- Legislation information -->
      <xsl:apply-templates
        select="f271:related(., 'CHE_MD_Legislation', 'legislationInformation', 'MD_Metadata')"
        mode="legislation"/>
    </che:CHE_MD_Metadata>
  </xsl:template>

  <!-- ================================================================
       metadata-standard: Direct CI_Citation processing (resolved object)
       ================================================================ -->
  <xsl:template match="eCH0271:CI_Citation" mode="metadata-standard">
    <mdb:metadataStandard>
      <xsl:apply-templates select="." mode="citation"/>
    </mdb:metadataStandard>
  </xsl:template>

  <!-- ================================================================
       reference-system: Direct MD_ReferenceSystem processing (resolved object)
       ================================================================ -->
  <xsl:template match="eCH0271:MD_ReferenceSystem" mode="reference-system">
    <mdb:referenceSystemInfo>
      <mrs:MD_ReferenceSystem>
        <xsl:if test="eCH0271:referenceSystemIdentifier[@ili:ref]">
          <xsl:variable name="rsIdentId" select="eCH0271:referenceSystemIdentifier/@ili:ref"/>
          <xsl:variable name="rsIdentObj" select="key('byTID', $rsIdentId)"/>
          <xsl:if test="$rsIdentObj">
            <mrs:referenceSystemIdentifier>
              <mcc:MD_Identifier>
                <!-- mcc:code is mandatory -->
                <xsl:choose>
                  <xsl:when test="f271:has-value($rsIdentObj/eCH0271:code)">
                    <mcc:code>
                      <xsl:apply-templates select="$rsIdentObj/eCH0271:code" mode="multilingual-text"/>
                    </mcc:code>
                  </xsl:when>
                  <xsl:otherwise>
                    <mcc:code gco:nilReason="missing"/>
                  </xsl:otherwise>
                </xsl:choose>
                <xsl:if test="normalize-space($rsIdentObj/eCH0271:codeSpace) != ''">
                  <mcc:codeSpace>
                    <gco:CharacterString>
                      <xsl:value-of select="normalize-space($rsIdentObj/eCH0271:codeSpace)"/>
                    </gco:CharacterString>
                  </mcc:codeSpace>
                </xsl:if>
              </mcc:MD_Identifier>
            </mrs:referenceSystemIdentifier>
          </xsl:if>
        </xsl:if>
      </mrs:MD_ReferenceSystem>
    </mdb:referenceSystemInfo>
  </xsl:template>

  <!-- ================================================================
       legislation: Direct CHE_MD_Legislation processing (resolved object)
       ================================================================ -->
  <xsl:template match="eCH0271:CHE_MD_Legislation" mode="legislation">
    <che:legislationInformation>
      <che:CHE_MD_Legislation>
        <!-- country: eCH-0271 ISO 3166-1 alpha-3 → lan:CountryCode alpha-2.
             eCH-0271 allows several countries (V1.1.0, Tableau 10: M, N), the
             CHE schema exactly one: a legislation with several countries is
             not converted, rather than silently losing countries. -->
        <xsl:variable name="countries" select="eCH0271:country[normalize-space() != '']"/>
        <xsl:if test="count($countries) > 1">
          <xsl:message terminate="yes"
            select="concat('eCH-0271 legislation ', (@ili:tid, '(no tid)')[1], ' has ',
                           count($countries), ' countries (',
                           string-join($countries/normalize-space(), ', '),
                           '): the CHE schema allows only one.')"/>
        </xsl:if>
        <xsl:for-each select="$countries">
          <che:country>
            <xsl:call-template name="country-code-element">
              <xsl:with-param name="value" select="normalize-space(.)"/>
            </xsl:call-template>
          </che:country>
        </xsl:for-each>

        <!-- language (ISO 639-1 in eCH-0271, ISO 639-2 in ISO CHE) -->
        <xsl:for-each select="eCH0271:language[normalize-space() != '']">
          <che:language>
            <xsl:call-template name="language-code">
              <xsl:with-param name="value" select="normalize-space()"/>
            </xsl:call-template>
          </che:language>
        </xsl:for-each>

        <!-- legislationType (CHE_CI_LegislationTypeCode: law, ordinance, other);
             eCH-0271 otherLegalProvision is the ISO-CHE 'other' code -->
        <xsl:for-each select="eCH0271:legislationType[normalize-space() != '']">
          <che:legislationType>
            <che:CHE_CI_LegislationTypeCode codeList="{$CL}CHE_CI_LegislationTypeCode" codeListValue="{normalize-space()}"/>
          </che:legislationType>
        </xsl:for-each>

        <!-- legislationLevel (CHE_MD_LevelCode: communal, cantonal, federal, other) -->
        <xsl:for-each select="eCH0271:legislationLevel[normalize-space() != '']">
          <che:legislationLevel>
            <che:CHE_MD_LevelCode codeList="{$CL}CHE_MD_LevelCode" codeListValue="{normalize-space()}"/>
          </che:legislationLevel>
        </xsl:for-each>

        <!-- internalReference (e.g., BLV 740.24) -->
        <xsl:for-each select="eCH0271:internalReference[normalize-space() != '']">
          <che:internalReference>
            <gco:CharacterString>
              <xsl:value-of select="normalize-space()"/>
            </gco:CharacterString>
          </che:internalReference>
        </xsl:for-each>

        <!-- legislationAcronym (0..1) -->
        <xsl:if test="normalize-space(eCH0271:legislationAcronym) != ''">
          <che:legislationAcronym>
            <gco:CharacterString>
              <xsl:value-of select="normalize-space(eCH0271:legislationAcronym)"/>
            </gco:CharacterString>
          </che:legislationAcronym>
        </xsl:if>

        <!-- legislationCitation -->
        <xsl:for-each select="f271:related(., 'CI_Citation', 'legislationCitation', 'CHE_MD_Legislation')">
          <che:legislationCitation>
            <xsl:apply-templates select="." mode="citation"/>
          </che:legislationCitation>
        </xsl:for-each>
      </che:CHE_MD_Legislation>
    </che:legislationInformation>
  </xsl:template>

</xsl:stylesheet>
