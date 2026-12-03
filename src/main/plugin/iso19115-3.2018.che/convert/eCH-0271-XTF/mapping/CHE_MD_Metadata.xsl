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
       - metadataScope: ili:ref reference → resolves via key()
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

      <!-- Metadata scope (ili:ref reference OR direct object OR via association) -->
      <xsl:choose>
        <!-- Priority 1: Direct reference in CHE_MD_Metadata -->
        <xsl:when test="eCH0271:metadataScope[@ili:ref]">
          <xsl:apply-templates select="eCH0271:metadataScope" mode="metadata-scope"/>
        </xsl:when>
        <!-- Priority 2: Direct MD_MetadataScope object (commented reference case) -->
        <xsl:when test="//eCH0271:MD_MetadataScope">
          <xsl:variable name="scopeObj" select="//eCH0271:MD_MetadataScope[1]"/>
          <mdb:metadataScope>
            <mdb:MD_MetadataScope>
              <mdb:resourceScope>
                <xsl:call-template name="scope-code">
                  <xsl:with-param name="value" select="normalize-space($scopeObj/eCH0271:resourceScope)"/>
                </xsl:call-template>
              </mdb:resourceScope>
              <xsl:if test="$scopeObj/eCH0271:name">
                <mdb:name>
                  <gco:CharacterString>
                    <xsl:value-of select="$scopeObj/eCH0271:name"/>
                  </gco:CharacterString>
                </mdb:name>
              </xsl:if>
            </mdb:MD_MetadataScope>
          </mdb:metadataScope>
        </xsl:when>
        <!-- Priority 3: Via association MD_MetadataMetadataScope -->
        <xsl:otherwise>
          <xsl:variable name="scopeAssoc"
            select="/ili:transfer/ili:datasection/eCH0271:eCH0271/eCH0271:MD_MetadataMetadataScope
                    [eCH0271:MD_Metadata/@ili:ref = $mdTID]"/>
          <xsl:variable name="scopeRef" select="$scopeAssoc/eCH0271:metadataScope/@ili:ref"/>
          <xsl:variable name="scopeObj" select="key('byTID', $scopeRef)"/>
          <xsl:apply-templates select="$scopeObj" mode="metadata-scope"/>
        </xsl:otherwise>
      </xsl:choose>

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

      <!-- metadata linkage (reference to this metadata record online) -->
      <mdb:metadataLinkage>
        <cit:CI_OnlineResource>
          <cit:linkage>
            <gco:CharacterString>
              <xsl:value-of select="concat('http://geocat.ch/geonetwork/srv/eng/catalog.search#/metadata/', normalize-space(f271:related(., 'MD_Identifier', 'metadataIdentifier')/eCH0271:code//*[local-name() = 'Text']))"/>
            </gco:CharacterString>
          </cit:linkage>
          <cit:function>
            <cit:CI_OnLineFunctionCode codeList="{$CL}CI_OnLineFunctionCode" codeListValue="information">information</cit:CI_OnLineFunctionCode>
          </cit:function>
        </cit:CI_OnlineResource>
      </mdb:metadataLinkage>

      <!-- Reference system info (direct ref OR direct MD_ReferenceSystem object OR via association) -->
      <xsl:choose>
        <xsl:when test="eCH0271:referenceSystemInfo[@ili:ref]">
          <xsl:apply-templates select="eCH0271:referenceSystemInfo" mode="reference-system"/>
        </xsl:when>
        <!-- Direct MD_ReferenceSystem object (commented reference case) -->
        <xsl:when test="//eCH0271:MD_ReferenceSystem">
          <xsl:variable name="refSysObj" select="//eCH0271:MD_ReferenceSystem[1]"/>
          <xsl:apply-templates select="$refSysObj" mode="reference-system"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:variable name="refSysAssoc"
            select="/ili:transfer/ili:datasection/eCH0271:eCH0271/eCH0271:MD_MetadataReferenceSystemInfo
                    [eCH0271:MD_Metadata/@ili:ref = $mdTID]"/>
          <xsl:if test="$refSysAssoc">
            <xsl:variable name="refSysRef" select="$refSysAssoc/eCH0271:referenceSystemInfo/@ili:ref"/>
            <xsl:variable name="refSysObj" select="key('byTID', $refSysRef)"/>
            <xsl:apply-templates select="$refSysObj" mode="reference-system"/>
          </xsl:if>
        </xsl:otherwise>
      </xsl:choose>

      <!-- Data identification (via MD_MetadataidentificationInfo association OR inverse reference) -->
      <xsl:choose>
        <xsl:when test="/ili:transfer/ili:datasection/eCH0271:eCH0271/eCH0271:MD_MetadataidentificationInfo
                        [eCH0271:MD_Metadata/@ili:ref = $mdTID]">
          <!-- Forward reference: Metadata → IdentificationInfo via association -->
          <xsl:variable name="dataIdAssoc"
            select="/ili:transfer/ili:datasection/eCH0271:eCH0271/eCH0271:MD_MetadataidentificationInfo
                    [eCH0271:MD_Metadata/@ili:ref = $mdTID]"/>
          <xsl:variable name="dataIdRef" select="$dataIdAssoc/eCH0271:identificationInfo/@ili:ref"/>
          <xsl:variable name="dataIdObj" select="key('byTID', $dataIdRef)"/>
          <xsl:apply-templates select="$dataIdObj" mode="data-id"/>
        </xsl:when>
        <xsl:otherwise>
          <!-- Inverse reference: CHE_MD_DataIdentification or SV_ServiceIdentification
               contains ref to this Metadata -->
          <xsl:variable name="dataIdObj"
            select="/ili:transfer/ili:datasection/eCH0271:eCH0271/(eCH0271:CHE_MD_DataIdentification | eCH0271:SV_ServiceIdentification)
                    [eCH0271:MD_Metadata/@ili:ref = $mdTID]"/>
          <xsl:if test="$dataIdObj">
            <xsl:apply-templates select="$dataIdObj" mode="data-id"/>
          </xsl:if>
        </xsl:otherwise>
      </xsl:choose>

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
                <mcc:code>
                  <xsl:apply-templates select="$rsIdentObj/eCH0271:code" mode="multilingual-text"/>
                </mcc:code>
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
        <!-- country (ISO 3166) - convert CHE to CH -->
        <xsl:if test="normalize-space(eCH0271:country) != ''">
          <che:country>
            <xsl:variable name="countryCode" select="normalize-space(eCH0271:country)"/>
            <xsl:variable name="mappedCountry">
              <xsl:choose>
                <xsl:when test="$countryCode = 'CHE'">CH</xsl:when>
                <xsl:otherwise><xsl:value-of select="$countryCode"/></xsl:otherwise>
              </xsl:choose>
            </xsl:variable>
            <lan:CountryCode codeList="{$CL}CountryCode" codeListValue="{$mappedCountry}"/>
          </che:country>
        </xsl:if>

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
