<?xml version="1.0" encoding="UTF-8"?>
<!-- eCH-0271-XTF → ISO 19115-3:2018 CHE: CHE_MD_DataIdentification mapping
     Handles dataset identification: title, abstract, status, contacts, extent, maintenance
     XSLT 2.0, Saxon HE 9.1+ compatible -->
<xsl:stylesheet version="2.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:ili="http://www.interlis.ch/xtf/2.4/INTERLIS"
  xmlns:eCH0271="http://www.interlis.ch/xtf/2.4/eCH0271"
  xmlns:f271="urn:ech0271-functions"
  xmlns:Localisation_V2="http://www.interlis.ch/xtf/2.4/Localisation_V2"
  xmlns:che="http://geocat.ch/che"
  xmlns:cit="http://standards.iso.org/iso/19115/-3/cit/2.0"
  xmlns:gco="http://standards.iso.org/iso/19115/-3/gco/1.0"
  xmlns:mcc="http://standards.iso.org/iso/19115/-3/mcc/1.0"
  xmlns:mco="http://standards.iso.org/iso/19115/-3/mco/1.0"
  xmlns:mdb="http://standards.iso.org/iso/19115/-3/mdb/2.0"
  xmlns:mri="http://standards.iso.org/iso/19115/-3/mri/1.0"
  exclude-result-prefixes="#all">

  <!-- ================================================================
       MD_RestrictionCode values of the plugin codelist
       ================================================================ -->
  <xsl:variable name="restrictionCodes" as="xs:string*"
    select="document('../../../loc/eng/codelists.xml')
            /codelists/codelist[@name = 'mco:MD_RestrictionCode']/entry/code/string()"/>

  <!-- Code of a restriction value: the value itself when it is in the codelist
       ('licence', the eCH-0271 spelling, is the codelist 'license'),
       otherwise empty -->
  <xsl:function name="f271:restriction-code-or-empty" as="xs:string?">
    <xsl:param name="value" as="item()"/>
    <xsl:variable name="v" select="normalize-space($value)"/>
    <xsl:sequence select="if ($v = $restrictionCodes) then $v
                          else if ($v = 'licence' and 'license' = $restrictionCodes) then 'license'
                          else ()"/>
  </xsl:function>

  <xsl:function name="f271:is-restriction-code" as="xs:boolean">
    <xsl:param name="value" as="item()"/>
    <xsl:sequence select="exists(f271:restriction-code-or-empty($value))"/>
  </xsl:function>

  <!-- Code to output for a restriction value: otherRestrictions when it is not a code -->
  <xsl:function name="f271:restriction-code" as="xs:string">
    <xsl:param name="value" as="item()"/>
    <xsl:sequence select="(f271:restriction-code-or-empty($value), 'otherRestrictions')[1]"/>
  </xsl:function>

  <!-- ================================================================
       CHE_MD_DataIdentification processor
       Main dataset identification: title, abstract, contacts, extent, maintenance
       ================================================================ -->
  <xsl:template match="eCH0271:CHE_MD_DataIdentification" mode="data-id">
    <mdb:identificationInfo>
      <che:CHE_MD_DataIdentification gco:isoType="mri:MD_DataIdentification">
        <!-- MD_Identification properties shared with SV_ServiceIdentification -->
        <xsl:call-template name="md-identification-common"/>

        <!-- Default Locale -->
        <xsl:for-each select="eCH0271:defaultLocale/eCH0271:PT_Locale">
          <mri:defaultLocale>
            <xsl:apply-templates select="." mode="locale">
              <xsl:with-param name="withId" select="false()"/>
            </xsl:apply-templates>
          </mri:defaultLocale>
        </xsl:for-each>

        <!-- Other Locales: one mri:otherLocale per PT_Locale -->
        <xsl:for-each select="eCH0271:otherLocale/eCH0271:PT_Locale">
          <mri:otherLocale>
            <xsl:apply-templates select="." mode="locale">
              <xsl:with-param name="withId" select="false()"/>
            </xsl:apply-templates>
          </mri:otherLocale>
        </xsl:for-each>
        
        <!-- CHE: Sub Topic Categories -->
        <xsl:for-each select="eCH0271:subTopicCategory[normalize-space()]">
          <che:subTopicCategory>
            <che:CHE_MD_SubTopicCategoryCode codeList="{$CL}CHE_MD_SubTopicCategoryCode"
                                             codeListValue="{normalize-space()}"/>
          </che:subTopicCategory>
        </xsl:for-each>

        <!-- CHE: Basic Geodata flag -->
        <xsl:if test="f271:has-value(eCH0271:basicGeodata)">
          <che:basicGeodata>
            <gco:Boolean>
              <xsl:value-of select="normalize-space(eCH0271:basicGeodata)"/>
            </gco:Boolean>
          </che:basicGeodata>
        </xsl:if>
        
        <!-- CHE: Basic Geodata Information -->
        <xsl:if test="eCH0271:basicGeodataInformation">
          <xsl:apply-templates select="eCH0271:basicGeodataInformation" mode="basic-geodata-info"/>
        </xsl:if>
      </che:CHE_MD_DataIdentification>
    </mdb:identificationInfo>
  </xsl:template>

  <!-- ================================================================
       MD_Identification properties (citation ... associatedResource), in ISO
       order, for the context CHE_MD_DataIdentification or SV_ServiceIdentification
       ================================================================ -->
  <xsl:template name="md-identification-common">
        <!-- Citation -->
        <xsl:for-each select="f271:related(., 'CI_Citation', 'citation')">
          <mri:citation>
            <xsl:apply-templates select="." mode="citation"/>
          </mri:citation>
        </xsl:for-each>
        
        <!-- Mandatory Abstract -->
        <mri:abstract>
          <xsl:apply-templates select="eCH0271:abstract" mode="multilingual-text"/>
        </mri:abstract>
        
        <!-- Status -->
        <xsl:if test="f271:has-value(eCH0271:status)">
          <mri:status>
            <mcc:MD_ProgressCode codeList="{$CL}MD_ProgressCode" codeListValue="{normalize-space(eCH0271:status)}">
              <xsl:value-of select="normalize-space(eCH0271:status)"/>
            </mcc:MD_ProgressCode>
          </mri:status>
        </xsl:if>
        
        <!-- Point of Contact (dataset-level) -->
        <xsl:for-each select="f271:related(., 'CI_Responsibility', 'pointOfContact')">
          <mri:pointOfContact>
            <xsl:apply-templates select="." mode="responsibility"/>
          </mri:pointOfContact>
        </xsl:for-each>
        
        <!-- Spatial Representation Type -->
        <xsl:for-each select="eCH0271:spatialRepresentationType[normalize-space() != '']">
          <mri:spatialRepresentationType>
            <mcc:MD_SpatialRepresentationTypeCode codeList="{$CL}MD_SpatialRepresentationTypeCode" codeListValue="{normalize-space()}">
              <xsl:value-of select="normalize-space()"/>
            </mcc:MD_SpatialRepresentationTypeCode>
          </mri:spatialRepresentationType>
        </xsl:for-each>

        <!-- Spatial Resolution: equivalent scale (1:denominator) and/or distance.
             ISO MD_Resolution is a union: one mri:spatialResolution per value -->
        <xsl:for-each select="f271:related(., 'MD_Resolution', 'spatialResolution', ('MD_DataIdentification', 'MD_Identification'))">
          <xsl:variable name="denominator"
            select="normalize-space(f271:related(., 'MD_RepresentativeFraction', 'equivalentScale')[1]/eCH0271:denominator)"/>
          <xsl:if test="normalize-space(eCH0271:distance) != ''">
            <mri:spatialResolution>
              <mri:MD_Resolution>
                <mri:distance>
                  <gco:Distance uom="m">
                    <xsl:value-of select="normalize-space(eCH0271:distance)"/>
                  </gco:Distance>
                </mri:distance>
              </mri:MD_Resolution>
            </mri:spatialResolution>
          </xsl:if>
          <xsl:if test="$denominator != ''">
            <mri:spatialResolution>
              <mri:MD_Resolution>
                <mri:equivalentScale>
                  <mri:MD_RepresentativeFraction>
                    <mri:denominator>
                      <gco:Integer>
                        <xsl:value-of select="$denominator"/>
                      </gco:Integer>
                    </mri:denominator>
                  </mri:MD_RepresentativeFraction>
                </mri:equivalentScale>
              </mri:MD_Resolution>
            </mri:spatialResolution>
          </xsl:if>
        </xsl:for-each>
        
        <!-- Topic Category -->
        <xsl:for-each select="eCH0271:topicCategory[normalize-space()]">
          <mri:topicCategory>
            <mri:MD_TopicCategoryCode>
              <xsl:value-of select="normalize-space()"/>
            </mri:MD_TopicCategoryCode>
          </mri:topicCategory>
        </xsl:for-each>
        
        <!-- Extent -->
        <xsl:for-each select="f271:related(., 'EX_Extent', 'extent', ('MD_DataIdentification', 'MD_Identification'))">
          <mri:extent>
            <xsl:apply-templates select="." mode="extent"/>
          </mri:extent>
        </xsl:for-each>

        <!-- Resource Maintenance -->
        <xsl:for-each select="f271:related(., 'CHE_MD_MaintenanceInformation', 'resourceMaintenance', 'MD_Identification')">
          <mri:resourceMaintenance>
            <xsl:apply-templates select="." mode="maintenance-object"/>
          </mri:resourceMaintenance>
        </xsl:for-each>

        <!-- Graphic Overview -->
        <xsl:for-each select="f271:related(., 'MD_BrowseGraphic', 'graphicOverview', 'MD_Identification')">
          <mri:graphicOverview>
            <xsl:apply-templates select="." mode="browse-graphic"/>
          </mri:graphicOverview>
        </xsl:for-each>

        <!-- Descriptive Keywords, grouped by thesaurus -->
        <xsl:call-template name="descriptive-keywords"/>

        <!-- Resource Constraints -->
        <xsl:for-each select="f271:related(., 'CHE_MD_LegalConstraints', 'resourceConstraints', 'MD_Identification')">
          <mri:resourceConstraints>
            <xsl:apply-templates select="." mode="legal-constraints"/>
          </mri:resourceConstraints>
        </xsl:for-each>

        <!-- Associated Resources: associatedResource_MD_Identification association;
             the metadataReference CI_Citation references its MD_AssociatedResource -->
        <xsl:for-each select="f271:related(., 'MD_AssociatedResource', 'associatedResource', 'MD_Identification')">
          <mri:associatedResource>
            <mri:MD_AssociatedResource>
              <mri:associationType>
                <mri:DS_AssociationTypeCode codeList="{$CL}DS_AssociationTypeCode"
                                            codeListValue="{normalize-space(eCH0271:associationType)}"/>
              </mri:associationType>
              <xsl:for-each select="f271:related(., 'CI_Citation', 'metadataReference', 'MD_AssociatedResource')[1]">
                <mri:metadataReference>
                  <xsl:apply-templates select="." mode="citation"/>
                </mri:metadataReference>
              </xsl:for-each>
            </mri:MD_AssociatedResource>
          </mri:associatedResource>
        </xsl:for-each>
  </xsl:template>

  <!-- ================================================================
       MD_BrowseGraphic: filename (URL) for thumbnail/overview
       ================================================================ -->
  <xsl:template match="eCH0271:MD_BrowseGraphic" mode="browse-graphic">
    <mcc:MD_BrowseGraphic>
      <xsl:if test="f271:has-value(eCH0271:fileName)">
        <mcc:fileName>
          <gco:CharacterString>
            <xsl:value-of select="normalize-space(eCH0271:fileName)"/>
          </gco:CharacterString>
        </mcc:fileName>
      </xsl:if>
      <xsl:if test="f271:has-value(eCH0271:fileDescription)">
        <mcc:fileDescription>
          <xsl:apply-templates select="eCH0271:fileDescription" mode="multilingual-text"/>
        </mcc:fileDescription>
      </xsl:if>
      <xsl:if test="f271:has-value(eCH0271:fileType)">
        <mcc:fileType>
          <gco:CharacterString>
            <xsl:value-of select="normalize-space(eCH0271:fileType)"/>
          </gco:CharacterString>
        </mcc:fileType>
      </xsl:if>
    </mcc:MD_BrowseGraphic>
  </xsl:template>

  <!-- ================================================================
       CHE_MD_LegalConstraints: useLimitation, accessConstraints,
       useConstraints and otherConstraints
       ================================================================ -->
  <xsl:template match="eCH0271:CHE_MD_LegalConstraints" mode="legal-constraints">
    <che:CHE_MD_LegalConstraints gco:isoType="mco:MD_LegalConstraints">
      <!-- useLimitation (multilingual text) -->
      <xsl:for-each select="eCH0271:useLimitation[f271:has-value(.)]">
        <mco:useLimitation>
          <xsl:apply-templates select="." mode="multilingual-text"/>
        </mco:useLimitation>
      </xsl:for-each>
      <!-- accessConstraints / useConstraints: free text in the XTF schema, a
           MD_RestrictionCode in ISO. Only codes of the plugin codelist are
           output; any other value becomes otherRestrictions and its text goes
           to otherConstraints. -->
      <xsl:for-each select="distinct-values(eCH0271:accessConstraints/f271:restriction-code(.))">
        <mco:accessConstraints>
          <mco:MD_RestrictionCode codeList="{$CL}MD_RestrictionCode" codeListValue="{.}">
            <xsl:value-of select="."/>
          </mco:MD_RestrictionCode>
        </mco:accessConstraints>
      </xsl:for-each>
      <xsl:for-each select="distinct-values(eCH0271:useConstraints/f271:restriction-code(.))">
        <mco:useConstraints>
          <mco:MD_RestrictionCode codeList="{$CL}MD_RestrictionCode" codeListValue="{.}">
            <xsl:value-of select="."/>
          </mco:MD_RestrictionCode>
        </mco:useConstraints>
      </xsl:for-each>
      <!-- otherConstraints (multilingual text): one per eCH-0271 otherConstraints [0..*] -->
      <xsl:for-each select="eCH0271:otherConstraints[f271:has-value(.)]">
        <mco:otherConstraints>
          <xsl:apply-templates select="." mode="multilingual-text"/>
        </mco:otherConstraints>
      </xsl:for-each>
      <!-- access/use constraint values that are not codes -->
      <xsl:for-each select="distinct-values((eCH0271:accessConstraints, eCH0271:useConstraints)
                                            [not(f271:is-restriction-code(.))]/normalize-space(.))">
        <mco:otherConstraints>
          <gco:CharacterString>
            <xsl:value-of select="."/>
          </gco:CharacterString>
        </mco:otherConstraints>
      </xsl:for-each>
    </che:CHE_MD_LegalConstraints>
  </xsl:template>

  <!-- ================================================================
       basic-geodata-info: CHE_MD_BasicGeodataInformation
       ================================================================ -->
  <xsl:template match="eCH0271:basicGeodataInformation" mode="basic-geodata-info">
    <che:basicGeodataInformation>
      <xsl:if test="eCH0271:CHE_MD_BasicGeodataInformation">
        <che:CHE_MD_BasicGeodataInformation>
          <che:basicGeodataID>
            <gco:CharacterString>
              <xsl:value-of select="normalize-space(eCH0271:CHE_MD_BasicGeodataInformation/eCH0271:basicGeodataID)"/>
            </gco:CharacterString>
          </che:basicGeodataID>
          <xsl:if test="f271:has-value(eCH0271:CHE_MD_BasicGeodataInformation/eCH0271:basicGeodataLegalLevel)">
            <che:basicGeodataLegalLevel>
              <che:CHE_MD_LevelCode codeList="{$CL}CHE_MD_LevelCode" codeListValue="{normalize-space(eCH0271:CHE_MD_BasicGeodataInformation/eCH0271:basicGeodataLegalLevel)}"/>
            </che:basicGeodataLegalLevel>
          </xsl:if>
          <xsl:if test="f271:has-value(eCH0271:CHE_MD_BasicGeodataInformation/eCH0271:basicGeodataResponsibilityLevel)">
            <che:basicGeodataResponsibilityLevel>
              <che:CHE_MD_LevelCode codeList="{$CL}CHE_MD_LevelCode" codeListValue="{normalize-space(eCH0271:CHE_MD_BasicGeodataInformation/eCH0271:basicGeodataResponsibilityLevel)}"/>
            </che:basicGeodataResponsibilityLevel>
          </xsl:if>
          <xsl:if test="f271:has-value(eCH0271:CHE_MD_BasicGeodataInformation/eCH0271:basicGeodataAccessLevel)">
            <che:basicGeodataAccessLevel>
              <che:CHE_MD_BasicGeodataAccessLevelCode codeList="{$CL}CHE_MD_BasicGeodataAccessLevelCode" codeListValue="{normalize-space(eCH0271:CHE_MD_BasicGeodataInformation/eCH0271:basicGeodataAccessLevel)}"/>
            </che:basicGeodataAccessLevel>
          </xsl:if>
          <xsl:for-each select="eCH0271:CHE_MD_BasicGeodataInformation/eCH0271:basicGeodataType[f271:has-value(.)]">
            <che:basicGeodataType>
              <che:CHE_MD_BasicGeodataTypeCode codeList="{$CL}CHE_MD_BasicGeodataTypeCode" codeListValue="{normalize-space(.)}"/>
            </che:basicGeodataType>
          </xsl:for-each>
        </che:CHE_MD_BasicGeodataInformation>
      </xsl:if>
    </che:basicGeodataInformation>
  </xsl:template>

</xsl:stylesheet>
