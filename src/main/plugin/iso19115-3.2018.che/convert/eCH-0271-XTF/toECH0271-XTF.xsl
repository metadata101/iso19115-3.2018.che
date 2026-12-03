<?xml version="1.0" encoding="UTF-8"?>
<!-- ISO 19115-3:2018 CHE → eCH0271 XTF 2.4 reverse converter
     Generates flat basket structure with proper @ili:tid/@ili:ref linking -->
<xsl:stylesheet version="2.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:ili="http://www.interlis.ch/xtf/2.4/INTERLIS"
  xmlns:eCH0271_1="http://www.interlis.ch/xtf/2.4/eCH0271_1"
  xmlns:Localisation_V2="http://www.interlis.ch/xtf/2.4/Localisation_V2"
  xmlns:che="http://geocat.ch/che"
  xmlns:mdb="http://standards.iso.org/iso/19115/-3/mdb/2.0"
  xmlns:mri="http://standards.iso.org/iso/19115/-3/mri/1.0"
  xmlns:mrd="http://standards.iso.org/iso/19115/-3/mrd/1.0"
  xmlns:cit="http://standards.iso.org/iso/19115/-3/cit/2.0"
  xmlns:gex="http://standards.iso.org/iso/19115/-3/gex/1.0"
  xmlns:mdq="http://standards.iso.org/iso/19157/-2/mdq/1.0"
  xmlns:srv="http://standards.iso.org/iso/19115/-3/srv/2.0"
  xmlns:mcc="http://standards.iso.org/iso/19115/-3/mcc/1.0"
  xmlns:lan="http://standards.iso.org/iso/19115/-3/lan/1.0"
  xmlns:gco="http://standards.iso.org/iso/19115/-3/gco/1.0"
  xmlns:mrl="http://standards.iso.org/iso/19115/-3/mrl/2.0"
  xmlns:mrs="http://standards.iso.org/iso/19115/-3/mrs/1.0"
  xmlns:mco="http://standards.iso.org/iso/19115/-3/mco/1.0"
  xmlns:mmi="http://standards.iso.org/iso/19115/-3/mmi/1.0"
  xmlns:mas="http://standards.iso.org/iso/19115/-3/mas/1.0"
  xmlns:gml="http://www.opengis.net/gml/3.2"
  xmlns:f271="urn:ech0271-functions"
  exclude-result-prefixes="xsl xs f271 che mdb mri mrd cit gex mdq mcc lan gco mrl mrs mco mmi mas gml srv">

  <xsl:output method="xml" version="1.0" encoding="UTF-8" indent="yes"/>
  <xsl:strip-space elements="*"/>

  <xsl:include href="utility/languages.xsl"/>

  <xsl:param name="uuid" as="xs:string?"/>

  <!-- INTERLIS XMLDateTime of an ISO cit:date (gco:Date or gco:DateTime):
       a date alone is completed with midnight -->
  <xsl:function name="f271:xtf-datetime" as="xs:string">
    <xsl:param name="isoDate" as="element()"/>
    <xsl:variable name="value" select="normalize-space(($isoDate/gco:DateTime, $isoDate/gco:Date)[1])"/>
    <xsl:sequence select="if (contains($value, 'T')) then $value else concat($value, 'T00:00:00.0')"/>
  </xsl:function>

  <!-- Root template: generate XTF transfer with flat basket -->
  <xsl:template match="/">
    <ili:transfer xmlns:ili="http://www.interlis.ch/xtf/2.4/INTERLIS" 
                  xmlns:eCH0271_1="http://www.interlis.ch/xtf/2.4/eCH0271_1" 
                  xmlns:Localisation_V2="http://www.interlis.ch/xtf/2.4/Localisation_V2" 
                  xmlns:geom="http://www.interlis.ch/geometry/1.0" 
                  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
      <ili:headersection>
        <ili:models>
          <ili:model>Units</ili:model>
          <ili:model>InternationalCodes_V2</ili:model>
          <ili:model>Localisation_V2</ili:model>
          <ili:model>eCH0271_1</ili:model>
        </ili:models>
      </ili:headersection>
      <ili:datasection>
        <!-- Wrap all elements in eCH0271 basket container for XTF 2.4 compliance -->
        <eCH0271_1:eCH0271 ili:bid="eCH0271_1.eCH0271">
          <!-- Generate all elements from CHE_MD_Metadata in flat structure -->
          <xsl:apply-templates select="//che:CHE_MD_Metadata | //mdb:MD_Metadata" mode="flatten"/>
        </eCH0271_1:eCH0271>
      </ili:datasection>
    </ili:transfer>
  </xsl:template>

  <!-- Main CHE_MD_Metadata: flatten all contained elements -->
  <xsl:template match="che:CHE_MD_Metadata | mdb:MD_Metadata" mode="flatten">
    <xsl:variable name="mdTID" select="generate-id(.)"/>
    <xsl:variable name="mdUUID">
      <xsl:choose>
        <xsl:when test="normalize-space($uuid) != ''">
          <xsl:value-of select="$uuid"/>
        </xsl:when>
        <xsl:when test="mdb:metadataIdentifier/*/mcc:code/gco:CharacterString">
          <xsl:value-of select="normalize-space(mdb:metadataIdentifier/*/mcc:code/gco:CharacterString)"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="concat('md-', generate-id(.))"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>

    <!-- Generate all referenced elements first (bottom-up) -->
    
    <!-- MD_Identifier for metadataIdentifier -->
    <xsl:if test="mdb:metadataIdentifier/*/mcc:code/gco:CharacterString">
      <xsl:variable name="mdIdTID" select="generate-id(mdb:metadataIdentifier)"/>
      <xsl:variable name="mdIdCode" select="normalize-space(mdb:metadataIdentifier/*/mcc:code/gco:CharacterString)"/>
      <eCH0271_1:MD_Identifier ili:tid="MDID_{$mdIdTID}">
        <eCH0271_1:code>
          <Localisation_V2:MultilingualMText>
            <Localisation_V2:LocalisedText>
              <Localisation_V2:LocalisedMText>
                <Localisation_V2:Language>fr</Localisation_V2:Language>
                <Localisation_V2:Text><xsl:value-of select="$mdIdCode"/></Localisation_V2:Text>
              </Localisation_V2:LocalisedMText>
            </Localisation_V2:LocalisedText>
          </Localisation_V2:MultilingualMText>
        </eCH0271_1:code>
        <xsl:if test="normalize-space(mdb:metadataIdentifier/*/mcc:codeSpace/gco:CharacterString) != ''">
          <eCH0271_1:codeSpace>
            <xsl:value-of select="normalize-space(mdb:metadataIdentifier/*/mcc:codeSpace/gco:CharacterString)"/>
          </eCH0271_1:codeSpace>
        </xsl:if>
      </eCH0271_1:MD_Identifier>
    </xsl:if>

    <!-- MD_Identifier for referenceSystemIdentifier -->
    <xsl:if test="mdb:referenceSystemInfo/*/mrs:referenceSystemIdentifier/mcc:MD_Identifier/mcc:code/gco:CharacterString">
      <xsl:variable name="refIdTID" select="generate-id(mdb:referenceSystemInfo[1]/*/mrs:referenceSystemIdentifier)"/>
      <xsl:variable name="refIdCode" select="normalize-space(mdb:referenceSystemInfo[1]/*/mrs:referenceSystemIdentifier/mcc:MD_Identifier/mcc:code/gco:CharacterString)"/>
      <eCH0271_1:MD_Identifier ili:tid="REFID_{$refIdTID}">
        <eCH0271_1:code>
          <Localisation_V2:MultilingualMText>
            <Localisation_V2:LocalisedText>
              <Localisation_V2:LocalisedMText>
                <Localisation_V2:Language>fr</Localisation_V2:Language>
                <Localisation_V2:Text><xsl:value-of select="$refIdCode"/></Localisation_V2:Text>
              </Localisation_V2:LocalisedMText>
            </Localisation_V2:LocalisedText>
          </Localisation_V2:MultilingualMText>
        </eCH0271_1:code>
        <xsl:if test="normalize-space(mdb:referenceSystemInfo[1]/*/mrs:referenceSystemIdentifier/mcc:MD_Identifier/mcc:codeSpace/gco:CharacterString) != ''">
          <eCH0271_1:codeSpace>
            <xsl:value-of select="normalize-space(mdb:referenceSystemInfo[1]/*/mrs:referenceSystemIdentifier/mcc:MD_Identifier/mcc:codeSpace/gco:CharacterString)"/>
          </eCH0271_1:codeSpace>
        </xsl:if>
      </eCH0271_1:MD_Identifier>
    </xsl:if>

    <!-- MD_MetadataScope -->
    <xsl:if test="mdb:metadataScope">
      <xsl:variable name="scopeTID" select="generate-id(mdb:metadataScope[1])"/>
      <eCH0271_1:MD_MetadataScope ili:tid="SCOPE_{$scopeTID}">
        <xsl:if test="mdb:metadataScope/mdb:MD_MetadataScope/mdb:resourceScope">
          <eCH0271_1:resourceScope>
            <xsl:value-of select="normalize-space((mdb:metadataScope/mdb:MD_MetadataScope/mdb:resourceScope/mdb:MD_ScopeCode | mdb:metadataScope/mdb:MD_MetadataScope/mdb:resourceScope)[1])"/>
          </eCH0271_1:resourceScope>
        </xsl:if>
        <xsl:if test="mdb:metadataScope/mdb:MD_MetadataScope/mdb:name">
          <eCH0271_1:name>
            <xsl:value-of select="normalize-space((mdb:metadataScope/mdb:MD_MetadataScope/mdb:name/gco:CharacterString | mdb:metadataScope/mdb:MD_MetadataScope/mdb:name)[1])"/>
          </eCH0271_1:name>
        </xsl:if>
      </eCH0271_1:MD_MetadataScope>
    </xsl:if>

    <!-- Contact/Responsibility elements and associated organisations -->
    <xsl:for-each select="mdb:contact | mdb:identificationInfo/*/mri:pointOfContact">
      <!-- Generate organisation first if referenced -->
      <xsl:variable name="partyElem" select="(cit:CI_Responsibility | cit:CI_ResponsibleParty)/cit:party[1]"/>
      <xsl:if test="$partyElem">
        <xsl:call-template name="generate-organisation">
          <xsl:with-param name="elem" select="$partyElem"/>
        </xsl:call-template>
        <!-- Generate address if exists (contact info) -->
        <xsl:if test="$partyElem/*/cit:contactInfo/cit:CI_Contact/cit:address/cit:CI_Address">
          <xsl:call-template name="generate-address">
            <xsl:with-param name="elem" select="$partyElem/*/cit:contactInfo/cit:CI_Contact/cit:address/cit:CI_Address"/>
          </xsl:call-template>
        </xsl:if>
        <!-- Generate individual for organisation if exists -->
        <xsl:if test="$partyElem/*/cit:individual/cit:CI_Individual">
          <xsl:call-template name="generate-individual">
            <xsl:with-param name="elem" select="$partyElem/*/cit:individual/cit:CI_Individual"/>
          </xsl:call-template>
        </xsl:if>
      </xsl:if>
      <!-- Then generate responsibility -->
      <xsl:call-template name="generate-responsibility">
        <xsl:with-param name="elem" select="."/>
      </xsl:call-template>
    </xsl:for-each>

    <!-- Generate maintenance information -->
    <xsl:for-each select="mdb:identificationInfo/*/mri:resourceMaintenance/che:CHE_MD_MaintenanceInformation | mdb:identificationInfo/*/mri:resourceMaintenance/mmi:MD_MaintenanceInformation">
      <xsl:call-template name="generate-maintenance-info">
        <xsl:with-param name="elem" select="."/>
      </xsl:call-template>
    </xsl:for-each>

    <!-- Generate browse graphics -->
    <xsl:for-each select="mdb:identificationInfo/*/mri:graphicOverview/mcc:MD_BrowseGraphic">
      <xsl:call-template name="generate-browse-graphic">
        <xsl:with-param name="elem" select="."/>
      </xsl:call-template>
    </xsl:for-each>

    <!-- Generate legal constraints -->
    <xsl:for-each select="mdb:identificationInfo/*/mri:resourceConstraints/che:CHE_MD_LegalConstraints">
      <xsl:call-template name="generate-legal-constraints">
        <xsl:with-param name="elem" select="."/>
      </xsl:call-template>
    </xsl:for-each>

    <!-- CHE_MD_Legislation and legislationCitation
         (che:legislationInformation is a property of che:CHE_MD_Metadata) -->
    <xsl:for-each select="che:legislationInformation/che:CHE_MD_Legislation | mdb:identificationInfo/*/che:legislationInformation/che:CHE_MD_Legislation">
      <xsl:call-template name="generate-legislation">
        <xsl:with-param name="elem" select="."/>
      </xsl:call-template>
      <eCH0271_1:MD_MetadatalegislationInformation>
        <eCH0271_1:MD_Metadata ili:ref="MD_{$mdTID}"/>
        <eCH0271_1:legislationInformation ili:ref="LEG_{generate-id(.)}"/>
      </eCH0271_1:MD_MetadatalegislationInformation>
      <!-- Also generate the legislationCitation if present -->
      <xsl:for-each select="che:legislationCitation/cit:CI_Citation">
        <xsl:call-template name="generate-citation">
          <xsl:with-param name="elem" select="."/>
        </xsl:call-template>
      </xsl:for-each>
    </xsl:for-each>

    <!-- Citation elements (from metadata standard and data identification) -->
    <xsl:for-each select="mdb:metadataStandard/*/descendant::cit:CI_Citation">
      <xsl:call-template name="generate-citation">
        <xsl:with-param name="elem" select="."/>
      </xsl:call-template>
    </xsl:for-each>
    <xsl:for-each select="mdb:identificationInfo/*/mri:citation/cit:CI_Citation">
      <xsl:call-template name="generate-citation">
        <xsl:with-param name="elem" select="."/>
      </xsl:call-template>
    </xsl:for-each>

    <!-- Extent and bounding boxes -->
    <xsl:for-each select="mdb:identificationInfo/*/mri:extent/gex:EX_Extent">
      <xsl:call-template name="generate-extent">
        <xsl:with-param name="elem" select="."/>
      </xsl:call-template>
    </xsl:for-each>

    <!-- Distribution elements -->
    <xsl:for-each select="mdb:distributionInfo/mrd:MD_Distribution">
      <xsl:call-template name="generate-distribution">
        <xsl:with-param name="elem" select="."/>
      </xsl:call-template>
    </xsl:for-each>

    <!-- Reference system: include the code from referenceSystemIdentifier -->
    <xsl:for-each select="mdb:referenceSystemInfo/mrs:MD_ReferenceSystem">
      <xsl:variable name="refSysTID" select="generate-id(.)"/>
      <eCH0271_1:MD_ReferenceSystem ili:tid="REFSYS_{$refSysTID}">
        <xsl:if test="mrs:referenceSystemIdentifier/mcc:MD_Identifier/mcc:code/gco:CharacterString">
          <xsl:variable name="refIdTID" select="generate-id(mrs:referenceSystemIdentifier)"/>
          <eCH0271_1:referenceSystemIdentifier ili:ref="REFID_{$refIdTID}"/>
        </xsl:if>
      </eCH0271_1:MD_ReferenceSystem>
    </xsl:for-each>

    <!-- CHE_MD_DataIdentification (main) -->
    <xsl:for-each select="mdb:identificationInfo[not(srv:SV_ServiceIdentification)]">
      <xsl:variable name="diTID" select="generate-id(.)"/>
      <eCH0271_1:CHE_MD_DataIdentification ili:tid="DI_{$diTID}">
        <xsl:if test="*/mri:abstract/gco:CharacterString | */mri:abstract/*/text()">
          <eCH0271_1:abstract>
            <Localisation_V2:MultilingualMText>
              <Localisation_V2:LocalisedText>
                <Localisation_V2:LocalisedMText>
                  <Localisation_V2:Language>fr</Localisation_V2:Language>
                  <Localisation_V2:Text><xsl:value-of select="normalize-space((*/mri:abstract/gco:CharacterString | */mri:abstract/*/text())[1])"/></Localisation_V2:Text>
                </Localisation_V2:LocalisedMText>
              </Localisation_V2:LocalisedText>
            </Localisation_V2:MultilingualMText>
          </eCH0271_1:abstract>
        </xsl:if>
        <xsl:if test="*/mri:status">
          <eCH0271_1:status>
            <xsl:value-of select="normalize-space((*/mri:status/mcc:MD_ProgressCode/@codeListValue | */mri:status/mcc:MD_ProgressCode/text())[1])"/>
          </eCH0271_1:status>
        </xsl:if>
        <xsl:for-each select="*/mri:spatialRepresentationType/mcc:MD_SpatialRepresentationTypeCode">
          <eCH0271_1:spatialRepresentationType>
            <xsl:value-of select="normalize-space(if (@codeListValue) then @codeListValue else text())"/>
          </eCH0271_1:spatialRepresentationType>
        </xsl:for-each>
        <xsl:if test="*/mri:topicCategory">
          <eCH0271_1:topicCategory>
            <xsl:value-of select="normalize-space((*/mri:topicCategory/mri:MD_TopicCategoryCode/text() | */mri:topicCategory/mri:MD_TopicCategoryCode)[1])"/>
          </eCH0271_1:topicCategory>
        </xsl:if>
        <!-- defaultLocale: inline PT_Locale (no OID needed) -->
        <xsl:if test="*/mri:defaultLocale/lan:PT_Locale">
          <eCH0271_1:defaultLocale>
            <xsl:call-template name="generate-default-locale">
              <xsl:with-param name="elem" select="*/mri:defaultLocale[1]/lan:PT_Locale[1]"/>
            </xsl:call-template>
          </eCH0271_1:defaultLocale>
        </xsl:if>
        <!-- subTopicCategory: BAG of CHE_MD_SubTopicCategoryCode -->
        <xsl:for-each select="*/che:subTopicCategory/che:CHE_MD_SubTopicCategoryCode">
          <eCH0271_1:subTopicCategory>
            <xsl:value-of select="normalize-space(if (@codeListValue) then @codeListValue else text())"/>
          </eCH0271_1:subTopicCategory>
        </xsl:for-each>
        <!-- basicGeodata flag -->
        <xsl:if test="*/che:basicGeodata/gco:Boolean">
          <eCH0271_1:basicGeodata>
            <xsl:value-of select="normalize-space(*/che:basicGeodata/gco:Boolean)"/>
          </eCH0271_1:basicGeodata>
        </xsl:if>
        <!-- basicGeodataInformation: inline (no OID needed) -->
        <xsl:if test="*/che:basicGeodataInformation">
          <eCH0271_1:basicGeodataInformation>
            <xsl:call-template name="generate-basicgeodatainformation">
              <xsl:with-param name="elem" select="*/che:basicGeodataInformation[1]"/>
            </xsl:call-template>
          </eCH0271_1:basicGeodataInformation>
        </xsl:if>
      </eCH0271_1:CHE_MD_DataIdentification>
    </xsl:for-each>

    <!-- SV_ServiceIdentification: MD_Identification properties, service type and
         versions, then its operations, access properties and service standards
         (operatesOn is not converted: it points to another record) -->
    <xsl:for-each select="mdb:identificationInfo/srv:SV_ServiceIdentification">
      <xsl:variable name="svTID" select="concat('DI_', generate-id(..))"/>
      <eCH0271_1:SV_ServiceIdentification ili:tid="{$svTID}">
        <xsl:for-each select="mri:status/mcc:MD_ProgressCode">
          <eCH0271_1:status><xsl:value-of select="normalize-space(if (@codeListValue) then @codeListValue else text())"/></eCH0271_1:status>
        </xsl:for-each>
        <xsl:for-each select="mri:spatialRepresentationType/mcc:MD_SpatialRepresentationTypeCode">
          <eCH0271_1:spatialRepresentationType><xsl:value-of select="normalize-space(if (@codeListValue) then @codeListValue else text())"/></eCH0271_1:spatialRepresentationType>
        </xsl:for-each>
        <xsl:for-each select="mri:topicCategory/mri:MD_TopicCategoryCode">
          <eCH0271_1:topicCategory><xsl:value-of select="normalize-space()"/></eCH0271_1:topicCategory>
        </xsl:for-each>
        <eCH0271_1:abstract>
          <xsl:call-template name="generate-mtext">
            <xsl:with-param name="elem" select="mri:abstract"/>
          </xsl:call-template>
        </eCH0271_1:abstract>
        <eCH0271_1:MD_Metadata ili:ref="MD_{$mdTID}"/>
        <xsl:for-each select="mri:citation/cit:CI_Citation[1]">
          <eCH0271_1:citation ili:ref="CIT_{generate-id(.)}"/>
        </xsl:for-each>
        <xsl:for-each select="srv:serviceTypeVersion/gco:CharacterString[normalize-space() != '']">
          <eCH0271_1:serviceTypeVersion><xsl:value-of select="normalize-space()"/></eCH0271_1:serviceTypeVersion>
        </xsl:for-each>
        <eCH0271_1:serviceType>
          <eCH0271_1:gml_CodeType>
            <eCH0271_1:code><xsl:value-of select="normalize-space(srv:serviceType/*[1])"/></eCH0271_1:code>
            <xsl:if test="normalize-space(srv:serviceType/*[1]/@codeSpace) != ''">
              <eCH0271_1:codeSpace><xsl:value-of select="normalize-space(srv:serviceType/*[1]/@codeSpace)"/></eCH0271_1:codeSpace>
            </xsl:if>
          </eCH0271_1:gml_CodeType>
        </eCH0271_1:serviceType>
      </eCH0271_1:SV_ServiceIdentification>

      <!-- containsOperations: SV_OperationMetadata, its connect points and the association -->
      <xsl:for-each select="srv:containsOperations/srv:SV_OperationMetadata">
        <xsl:variable name="opTID" select="concat('OP_', generate-id(.))"/>
        <eCH0271_1:SV_OperationMetadata ili:tid="{$opTID}">
          <eCH0271_1:operationName><xsl:value-of select="normalize-space(srv:operationName/gco:CharacterString)"/></eCH0271_1:operationName>
          <xsl:for-each select="srv:distributedComputingPlatform/srv:DCPList">
            <eCH0271_1:distributedComputingPlatform><xsl:value-of select="normalize-space(if (@codeListValue) then @codeListValue else text())"/></eCH0271_1:distributedComputingPlatform>
          </xsl:for-each>
          <xsl:if test="srv:operationDescription">
            <eCH0271_1:operationDescription>
              <xsl:call-template name="generate-mtext">
                <xsl:with-param name="elem" select="srv:operationDescription"/>
              </xsl:call-template>
            </eCH0271_1:operationDescription>
          </xsl:if>
        </eCH0271_1:SV_OperationMetadata>
        <xsl:for-each select="srv:connectPoint/cit:CI_OnlineResource">
          <xsl:call-template name="generate-online-resource">
            <xsl:with-param name="elem" select="."/>
            <xsl:with-param name="operationTID" select="$opTID"/>
          </xsl:call-template>
        </xsl:for-each>
        <eCH0271_1:containsOperationsSV_ServiceIdentification>
          <eCH0271_1:containsOperations ili:ref="{$opTID}"/>
          <eCH0271_1:SV_ServiceIdentification ili:ref="{$svTID}"/>
        </eCH0271_1:containsOperationsSV_ServiceIdentification>
      </xsl:for-each>

      <!-- accessProperties: MD_StandardOrderProcess referencing the service -->
      <xsl:for-each select="srv:accessProperties/mrd:MD_StandardOrderProcess">
        <eCH0271_1:MD_StandardOrderProcess ili:tid="SOP_{generate-id(.)}">
          <xsl:if test="normalize-space(mrd:fees/gco:CharacterString) != ''">
            <eCH0271_1:fees><xsl:value-of select="normalize-space(mrd:fees/gco:CharacterString)"/></eCH0271_1:fees>
          </xsl:if>
          <eCH0271_1:SV_ServiceIdentification ili:ref="{$svTID}"/>
        </eCH0271_1:MD_StandardOrderProcess>
      </xsl:for-each>

      <!-- serviceStandard: CI_Citation referencing the service -->
      <xsl:for-each select="srv:serviceStandard/cit:CI_Citation">
        <xsl:call-template name="generate-citation">
          <xsl:with-param name="elem" select="."/>
          <xsl:with-param name="serviceTID" select="$svTID"/>
        </xsl:call-template>
      </xsl:for-each>
    </xsl:for-each>

    <!-- Associated resources: MD_AssociatedResource, its metadataReference
         CI_Citation (which references it) and the association to the identification -->
    <xsl:for-each select="mdb:identificationInfo/*/mri:associatedResource/mri:MD_AssociatedResource">
      <xsl:variable name="arTID" select="concat('AR_', generate-id(.))"/>
      <eCH0271_1:MD_AssociatedResource ili:tid="{$arTID}">
        <eCH0271_1:associationType>
          <xsl:value-of select="normalize-space((mri:associationType/mri:DS_AssociationTypeCode/@codeListValue, mri:associationType/mri:DS_AssociationTypeCode)[normalize-space() != ''][1])"/>
        </eCH0271_1:associationType>
      </eCH0271_1:MD_AssociatedResource>
      <xsl:for-each select="(mri:metadataReference/cit:CI_Citation, mri:name/cit:CI_Citation)[1]">
        <xsl:call-template name="generate-citation">
          <xsl:with-param name="elem" select="."/>
          <xsl:with-param name="associatedResourceTID" select="$arTID"/>
        </xsl:call-template>
      </xsl:for-each>
      <eCH0271_1:associatedResource_MD_Identification>
        <eCH0271_1:associatedResource ili:ref="{$arTID}"/>
        <eCH0271_1:MD_Identification ili:ref="DI_{generate-id(ancestor::mdb:identificationInfo)}"/>
      </eCH0271_1:associatedResource_MD_Identification>
    </xsl:for-each>

    <!-- Data quality: DQ_DataQuality (metadata and scope references), its scope,
         its reports (DQ_DomainConsistency + reportDQ_DataQuality association) and
         their conformance results with specification citations -->
    <xsl:for-each select="mdb:dataQualityInfo/mdq:DQ_DataQuality">
      <xsl:variable name="dqTID" select="concat('DQ_', generate-id(.))"/>
      <xsl:variable name="scope" select="mdq:scope/mcc:MD_Scope[mcc:level/mcc:MD_ScopeCode][1]"/>
      <xsl:if test="$scope">
        <eCH0271_1:MD_Scope ili:tid="DQSCOPE_{generate-id($scope)}">
          <eCH0271_1:level>
            <xsl:value-of select="normalize-space(($scope/mcc:level/mcc:MD_ScopeCode/@codeListValue, $scope/mcc:level/mcc:MD_ScopeCode)[normalize-space() != ''][1])"/>
          </eCH0271_1:level>
        </eCH0271_1:MD_Scope>
      </xsl:if>
      <eCH0271_1:DQ_DataQuality ili:tid="{$dqTID}">
        <eCH0271_1:MD_Metadata ili:ref="MD_{$mdTID}"/>
        <xsl:if test="$scope">
          <eCH0271_1:scope ili:ref="DQSCOPE_{generate-id($scope)}"/>
        </xsl:if>
      </eCH0271_1:DQ_DataQuality>
      <xsl:for-each select="mdq:report/*">
        <xsl:variable name="dqeTID" select="concat('DQE_', generate-id(.))"/>
        <eCH0271_1:DQ_DomainConsistency ili:tid="{$dqeTID}"/>
        <eCH0271_1:reportDQ_DataQuality>
          <eCH0271_1:report ili:ref="{$dqeTID}"/>
          <eCH0271_1:DQ_Quality ili:ref="{$dqTID}"/>
        </eCH0271_1:reportDQ_DataQuality>
        <xsl:for-each select="mdq:result/mdq:DQ_ConformanceResult">
          <xsl:variable name="dqrTID" select="concat('DQR_', generate-id(.))"/>
          <eCH0271_1:DQ_ConformanceResult ili:tid="{$dqrTID}">
            <eCH0271_1:DQ_Element ili:ref="{$dqeTID}"/>
            <xsl:if test="normalize-space(mdq:explanation/gco:CharacterString) != ''">
              <eCH0271_1:explanation><xsl:value-of select="normalize-space(mdq:explanation/gco:CharacterString)"/></eCH0271_1:explanation>
            </xsl:if>
            <eCH0271_1:pass><xsl:value-of select="normalize-space(mdq:pass/gco:Boolean)"/></eCH0271_1:pass>
          </eCH0271_1:DQ_ConformanceResult>
          <xsl:for-each select="mdq:specification/cit:CI_Citation">
            <xsl:call-template name="generate-citation">
              <xsl:with-param name="elem" select="."/>
              <xsl:with-param name="conformanceResultTID" select="$dqrTID"/>
            </xsl:call-template>
          </xsl:for-each>
        </xsl:for-each>
      </xsl:for-each>
    </xsl:for-each>

    <!-- Lineage: LI_Lineage (statement), its sources and their scope -->
    <xsl:for-each select="mdb:resourceLineage/mrl:LI_Lineage">
      <xsl:variable name="linTID" select="concat('LIN_', generate-id(.))"/>
      <eCH0271_1:LI_Lineage ili:tid="{$linTID}">
        <xsl:if test="mrl:statement">
          <eCH0271_1:statement>
            <xsl:call-template name="generate-mtext">
              <xsl:with-param name="elem" select="mrl:statement"/>
            </xsl:call-template>
          </eCH0271_1:statement>
        </xsl:if>
        <eCH0271_1:MD_Metadata ili:ref="MD_{$mdTID}"/>
      </eCH0271_1:LI_Lineage>
      <xsl:for-each select="mrl:source/mrl:LI_Source">
        <xsl:variable name="srcTID" select="concat('SRC_', generate-id(.))"/>
        <eCH0271_1:LI_Source ili:tid="{$srcTID}">
          <xsl:if test="mrl:description">
            <eCH0271_1:description>
              <xsl:call-template name="generate-mtext">
                <xsl:with-param name="elem" select="mrl:description"/>
              </xsl:call-template>
            </eCH0271_1:description>
          </xsl:if>
        </eCH0271_1:LI_Source>
        <eCH0271_1:sourceLI_Lineage>
          <eCH0271_1:source ili:ref="{$srcTID}"/>
          <eCH0271_1:LI_Lineage ili:ref="{$linTID}"/>
        </eCH0271_1:sourceLI_Lineage>
        <!-- scope: level only (its extent is not converted) -->
        <xsl:for-each select="mrl:scope/mcc:MD_Scope[mcc:level/mcc:MD_ScopeCode]">
          <eCH0271_1:MD_Scope ili:tid="LSCOPE_{generate-id(.)}">
            <eCH0271_1:level>
              <xsl:value-of select="normalize-space((mcc:level/mcc:MD_ScopeCode/@codeListValue, mcc:level/mcc:MD_ScopeCode)[normalize-space() != ''][1])"/>
            </eCH0271_1:level>
            <eCH0271_1:LI_Source ili:ref="{$srcTID}"/>
          </eCH0271_1:MD_Scope>
        </xsl:for-each>
      </xsl:for-each>
    </xsl:for-each>

    <!-- Application schema information, its name CI_Citation (which references it)
         and the association to the metadata -->
    <xsl:for-each select="mdb:applicationSchemaInfo/mas:MD_ApplicationSchemaInformation">
      <xsl:variable name="asiTID" select="concat('ASI_', generate-id(.))"/>
      <eCH0271_1:MD_ApplicationSchemaInformation ili:tid="{$asiTID}">
        <eCH0271_1:schemaLanguage><xsl:value-of select="normalize-space(mas:schemaLanguage/gco:CharacterString)"/></eCH0271_1:schemaLanguage>
        <eCH0271_1:constraintLanguage><xsl:value-of select="normalize-space(mas:constraintLanguage/gco:CharacterString)"/></eCH0271_1:constraintLanguage>
      </eCH0271_1:MD_ApplicationSchemaInformation>
      <xsl:for-each select="mas:name/cit:CI_Citation[1]">
        <xsl:call-template name="generate-citation">
          <xsl:with-param name="elem" select="."/>
          <xsl:with-param name="applicationSchemaTID" select="$asiTID"/>
        </xsl:call-template>
      </xsl:for-each>
      <eCH0271_1:applicationSchemaInfoMD_Metadata>
        <eCH0271_1:applicationSchemaInfo ili:ref="{$asiTID}"/>
        <eCH0271_1:MD_Metadata ili:ref="MD_{$mdTID}"/>
      </eCH0271_1:applicationSchemaInfoMD_Metadata>
    </xsl:for-each>

    <!-- Main CHE_MD_Metadata - only allowed elements per schema -->
    <eCH0271_1:CHE_MD_Metadata ili:tid="MD_{$mdTID}">
      <!-- Only 3 properties allowed: defaultLocale, otherLocale, dateInfo -->
      
      <!-- defaultLocale -->
      <xsl:if test="mdb:defaultLocale">
        <eCH0271_1:defaultLocale>
          <xsl:call-template name="generate-default-locale">
            <xsl:with-param name="elem" select="mdb:defaultLocale[1]/*[1]"/>
          </xsl:call-template>
        </eCH0271_1:defaultLocale>
      </xsl:if>

      <!-- otherLocale: BAG of PT_Locale -->
      <xsl:for-each select="mdb:otherLocale | mdb:defaultLocale[position() > 1]">
        <eCH0271_1:otherLocale>
          <xsl:call-template name="generate-default-locale">
            <xsl:with-param name="elem" select="./*[1]"/>
          </xsl:call-template>
        </eCH0271_1:otherLocale>
      </xsl:for-each>

      <!-- dateInfo: BAG {1..*} OF CI_Date (inline STRUCTURE, no OID) -->
      <xsl:for-each select="mdb:dateInfo/*">
        <eCH0271_1:dateInfo>
          <eCH0271_1:CI_Date>
            <!-- date: MANDATORY DateTime -->
            <xsl:if test="cit:date/gco:Date | cit:date/gco:DateTime">
              <eCH0271_1:date>
                <xsl:value-of select="f271:xtf-datetime(cit:date)"/>
              </eCH0271_1:date>
            </xsl:if>
            <!-- dateType: MANDATORY CI_DateTypeCode -->
            <xsl:if test="cit:dateType/cit:CI_DateTypeCode">
              <eCH0271_1:dateType>
                <xsl:value-of select="normalize-space((cit:dateType/cit:CI_DateTypeCode/@codeListValue | cit:dateType/cit:CI_DateTypeCode/text())[1])"/>
              </eCH0271_1:dateType>
            </xsl:if>
          </eCH0271_1:CI_Date>
        </eCH0271_1:dateInfo>
      </xsl:for-each>
    </eCH0271_1:CHE_MD_Metadata>
  </xsl:template>

  <!-- Generate CHE_CI_Organisation with contact info and individual -->
  <xsl:template name="generate-organisation">
    <xsl:param name="elem"/>
    <xsl:variable name="partyTID" select="generate-id($elem)"/>
    <xsl:if test="$elem/che:CHE_CI_Organisation | $elem/cit:CI_Organisation">
      <eCH0271_1:CHE_CI_Organisation ili:tid="PARTY_{$partyTID}">
        <xsl:if test="($elem/che:CHE_CI_Organisation | $elem/cit:CI_Organisation)/cit:name/gco:CharacterString">
          <xsl:variable name="orgName" select="normalize-space(($elem/che:CHE_CI_Organisation | $elem/cit:CI_Organisation)/cit:name/gco:CharacterString)"/>
          <eCH0271_1:name>
            <Localisation_V2:MultilingualMText>
              <Localisation_V2:LocalisedText>
                <Localisation_V2:LocalisedMText>
                  <Localisation_V2:Language>fr</Localisation_V2:Language>
                  <Localisation_V2:Text><xsl:value-of select="$orgName"/></Localisation_V2:Text>
                </Localisation_V2:LocalisedMText>
              </Localisation_V2:LocalisedText>
            </Localisation_V2:MultilingualMText>
          </eCH0271_1:name>
        </xsl:if>
        <!-- Contact info and individual are commented out in INTERLIS structure -->
        <xsl:if test="($elem/che:CHE_CI_Organisation | $elem/cit:CI_Organisation)/che:organisationAcronym/gco:CharacterString">
          <eCH0271_1:organisationAcronym>
            <xsl:value-of select="normalize-space(($elem/che:CHE_CI_Organisation | $elem/cit:CI_Organisation)/che:organisationAcronym/gco:CharacterString)"/>
          </eCH0271_1:organisationAcronym>
        </xsl:if>
      </eCH0271_1:CHE_CI_Organisation>
    </xsl:if>
  </xsl:template>

  <!-- Generate CI_Responsibility with CHE_CI_Organisation -->
  <xsl:template name="generate-responsibility">
    <xsl:param name="elem"/>
    <xsl:variable name="respTID" select="generate-id($elem)"/>
    <xsl:if test="$elem/cit:CI_Responsibility | $elem/cit:CI_ResponsibleParty">
      <eCH0271_1:CI_Responsibility ili:tid="RESP_{$respTID}">
        <!-- Extract role code -->
        <xsl:variable name="roleCode">
          <xsl:choose>
            <xsl:when test="($elem/cit:CI_Responsibility | $elem/cit:CI_ResponsibleParty)/cit:role/cit:CI_RoleCode/@codeListValue">
              <xsl:value-of select="normalize-space(($elem/cit:CI_Responsibility | $elem/cit:CI_ResponsibleParty)/cit:role/cit:CI_RoleCode/@codeListValue)"/>
            </xsl:when>
            <xsl:when test="($elem/cit:CI_Responsibility | $elem/cit:CI_ResponsibleParty)/cit:role/cit:CI_RoleCode/text()">
              <xsl:value-of select="normalize-space(($elem/cit:CI_Responsibility | $elem/cit:CI_ResponsibleParty)/cit:role/cit:CI_RoleCode/text())"/>
            </xsl:when>
          </xsl:choose>
        </xsl:variable>
        <xsl:if test="$roleCode != ''">
          <eCH0271_1:role><xsl:value-of select="$roleCode"/></eCH0271_1:role>
        </xsl:if>
        <!-- Party reference is handled via ASSOCIATION CI_Responsibilityparty -->
        <!-- INTERLIS ASSOCIATION: party - {1..*} CI_Party means each CI_Responsibility must reference a CI_Party (CHE_CI_Organisation or CI_Individual) -->
        <!-- However, this is enforced by the presence of CHE_CI_Organisation/CI_Individual with proper OID, not by direct reference in CI_Responsibility -->
      </eCH0271_1:CI_Responsibility>
    </xsl:if>
  </xsl:template>

  <!-- Generate CI_Citation with dates -->
  <xsl:template name="generate-citation">
    <xsl:param name="elem"/>
    <!-- Optional TIDs of the object this citation names (eCH-0271 holds the
         reference on the citation side) -->
    <xsl:param name="applicationSchemaTID" as="xs:string?"/>
    <xsl:param name="associatedResourceTID" as="xs:string?"/>
    <xsl:param name="conformanceResultTID" as="xs:string?"/>
    <xsl:param name="serviceTID" as="xs:string?"/>
    <xsl:variable name="citTID" select="generate-id($elem)"/>
    <eCH0271_1:CI_Citation ili:tid="CIT_{$citTID}">
      <xsl:if test="$elem/cit:title/gco:CharacterString">
        <xsl:variable name="citTitle" select="normalize-space($elem/cit:title/gco:CharacterString)"/>
        <eCH0271_1:title>
          <Localisation_V2:MultilingualMText>
            <Localisation_V2:LocalisedText>
              <Localisation_V2:LocalisedMText>
                <Localisation_V2:Language>fr</Localisation_V2:Language>
                <Localisation_V2:Text><xsl:value-of select="$citTitle"/></Localisation_V2:Text>
              </Localisation_V2:LocalisedMText>
            </Localisation_V2:LocalisedText>
          </Localisation_V2:MultilingualMText>
        </eCH0271_1:title>
      </xsl:if>
      <xsl:if test="normalize-space($elem/cit:edition/gco:CharacterString) != ''">
        <eCH0271_1:edition>
          <xsl:value-of select="normalize-space($elem/cit:edition/gco:CharacterString)"/>
        </eCH0271_1:edition>
      </xsl:if>
      <!-- alternateTitle: 0..1 in eCH-0271, first one kept -->
      <xsl:for-each select="$elem/cit:alternateTitle[normalize-space(gco:CharacterString) != ''][1]">
        <eCH0271_1:alternateTitle>
          <Localisation_V2:MultilingualMText>
            <Localisation_V2:LocalisedText>
              <Localisation_V2:LocalisedMText>
                <Localisation_V2:Language>fr</Localisation_V2:Language>
                <Localisation_V2:Text><xsl:value-of select="normalize-space(gco:CharacterString)"/></Localisation_V2:Text>
              </Localisation_V2:LocalisedMText>
            </Localisation_V2:LocalisedText>
          </Localisation_V2:MultilingualMText>
        </eCH0271_1:alternateTitle>
      </xsl:for-each>
      <!-- Process date elements from ISO citation -->
      <xsl:for-each select="$elem/cit:date/cit:CI_Date">
        <eCH0271_1:date>
          <eCH0271_1:CI_Date>
            <xsl:if test="cit:date/gco:Date | cit:date/gco:DateTime">
              <eCH0271_1:date>
                <xsl:value-of select="f271:xtf-datetime(cit:date)"/>
              </eCH0271_1:date>
            </xsl:if>
            <xsl:if test="cit:dateType">
              <eCH0271_1:dateType>
                <xsl:variable name="dtCode" select="normalize-space((cit:dateType/cit:CI_DateTypeCode/@codeListValue | cit:dateType/cit:CI_DateTypeCode/text())[1])"/>
                <xsl:choose>
                  <xsl:when test="$dtCode = 'revised'">revision</xsl:when>
                  <xsl:otherwise><xsl:value-of select="$dtCode"/></xsl:otherwise>
                </xsl:choose>
              </eCH0271_1:dateType>
            </xsl:if>
          </eCH0271_1:CI_Date>
        </eCH0271_1:date>
      </xsl:for-each>
      <xsl:if test="$conformanceResultTID">
        <eCH0271_1:DQ_ConformanceResult ili:ref="{$conformanceResultTID}"/>
      </xsl:if>
      <xsl:if test="$applicationSchemaTID">
        <eCH0271_1:MD_ApplicationSchemaInformation ili:ref="{$applicationSchemaTID}"/>
      </xsl:if>
      <xsl:if test="$associatedResourceTID">
        <eCH0271_1:MD_AssociatedResource ili:ref="{$associatedResourceTID}"/>
      </xsl:if>
      <xsl:if test="$serviceTID">
        <eCH0271_1:SV_ServiceIdentification ili:ref="{$serviceTID}"/>
      </xsl:if>
    </eCH0271_1:CI_Citation>
  </xsl:template>

  <!-- Localisation_V2:MultilingualMText of an ISO text property
       (same convention as the other texts of this converter: one 'fr' entry) -->
  <xsl:template name="generate-mtext">
    <xsl:param name="elem"/>
    <Localisation_V2:MultilingualMText>
      <Localisation_V2:LocalisedText>
        <Localisation_V2:LocalisedMText>
          <Localisation_V2:Language>fr</Localisation_V2:Language>
          <Localisation_V2:Text><xsl:value-of select="normalize-space(($elem/gco:CharacterString, $elem//lan:LocalisedCharacterString)[normalize-space() != ''][1])"/></Localisation_V2:Text>
        </Localisation_V2:LocalisedMText>
      </Localisation_V2:LocalisedText>
    </Localisation_V2:MultilingualMText>
  </xsl:template>

  <!-- INTERLIS XMLDateTime of an ISO/GML date or date-time string -->
  <xsl:function name="f271:xtf-datetime-string" as="xs:string">
    <xsl:param name="value" as="xs:string?"/>
    <xsl:variable name="v" select="normalize-space($value)"/>
    <xsl:sequence select="if (contains($v, 'T')) then $v else concat($v, 'T00:00:00.0')"/>
  </xsl:function>

  <!-- Generate CI_Individual -->
  <xsl:template name="generate-individual">
    <xsl:param name="elem"/>
    <xsl:variable name="individualTID" select="generate-id($elem)"/>
    <eCH0271_1:CI_Individual ili:tid="INDIVIDUAL_{$individualTID}">
      <xsl:if test="$elem/cit:name/gco:CharacterString">
        <xsl:variable name="indName" select="normalize-space($elem/cit:name/gco:CharacterString)"/>
        <eCH0271_1:name>
          <Localisation_V2:MultilingualMText>
            <Localisation_V2:LocalisedText>
              <Localisation_V2:LocalisedMText>
                <Localisation_V2:Language>fr</Localisation_V2:Language>
                <Localisation_V2:Text><xsl:value-of select="$indName"/></Localisation_V2:Text>
              </Localisation_V2:LocalisedMText>
            </Localisation_V2:LocalisedText>
          </Localisation_V2:MultilingualMText>
        </eCH0271_1:name>
      </xsl:if>
      <xsl:if test="$elem/cit:positionName/gco:CharacterString">
        <eCH0271_1:positionName>
          <xsl:value-of select="normalize-space($elem/cit:positionName/gco:CharacterString)"/>
        </eCH0271_1:positionName>
      </xsl:if>
    </eCH0271_1:CI_Individual>
  </xsl:template>

  <!-- Generate EX_Extent -->
  <xsl:template name="generate-extent">
    <xsl:param name="elem"/>
    <xsl:variable name="extTID" select="generate-id($elem)"/>
    <eCH0271_1:EX_Extent ili:tid="EXT_{$extTID}">
      <!-- Add description if present -->
      <xsl:if test="$elem/gex:description/gco:CharacterString">
        <xsl:variable name="extDesc" select="normalize-space($elem/gex:description/gco:CharacterString)"/>
        <eCH0271_1:description>
          <Localisation_V2:MultilingualMText>
            <Localisation_V2:LocalisedText>
              <Localisation_V2:LocalisedMText>
                <Localisation_V2:Language>fr</Localisation_V2:Language>
                <Localisation_V2:Text><xsl:value-of select="$extDesc"/></Localisation_V2:Text>
              </Localisation_V2:LocalisedMText>
            </Localisation_V2:LocalisedText>
          </Localisation_V2:MultilingualMText>
        </eCH0271_1:description>
      </xsl:if>
    </eCH0271_1:EX_Extent>
    <!-- Generate bbox elements -->
    <xsl:for-each select="$elem/gex:geographicElement/gex:EX_GeographicBoundingBox">
      <xsl:call-template name="generate-bbox">
        <xsl:with-param name="elem" select="."/>
      </xsl:call-template>
    </xsl:for-each>
    <!-- Temporal elements: gml:TimePeriod (begin/end positions or instants)
         or gml:TimeInstant → TM_Primitive begin/end -->
    <xsl:for-each select="$elem/gex:temporalElement/gex:EX_TemporalExtent[gex:extent/*]">
      <xsl:variable name="time" select="gex:extent/*[1]"/>
      <xsl:variable name="begin" select="($time/gml:beginPosition, $time/gml:begin//gml:timePosition, $time/gml:timePosition)[normalize-space() != ''][1]"/>
      <xsl:variable name="end" select="($time/gml:endPosition, $time/gml:end//gml:timePosition)[normalize-space() != ''][1]"/>
      <xsl:if test="$begin">
        <eCH0271_1:EX_TemporalExtent ili:tid="TEXT_{generate-id(.)}">
          <eCH0271_1:extent>
            <eCH0271_1:TM_Primitive>
              <eCH0271_1:begin><xsl:value-of select="f271:xtf-datetime-string($begin)"/></eCH0271_1:begin>
              <xsl:if test="$end">
                <eCH0271_1:end><xsl:value-of select="f271:xtf-datetime-string($end)"/></eCH0271_1:end>
              </xsl:if>
            </eCH0271_1:TM_Primitive>
          </eCH0271_1:extent>
        </eCH0271_1:EX_TemporalExtent>
        <eCH0271_1:EX_ExtenttemporalElement>
          <eCH0271_1:EX_Extent ili:ref="EXT_{$extTID}"/>
          <eCH0271_1:temporalElement ili:ref="TEXT_{generate-id(.)}"/>
        </eCH0271_1:EX_ExtenttemporalElement>
      </xsl:if>
    </xsl:for-each>
    <!-- Vertical elements (the vertical CRS is not converted) -->
    <xsl:for-each select="$elem/gex:verticalElement/gex:EX_VerticalExtent">
      <eCH0271_1:EX_VerticalExtent ili:tid="VEXT_{generate-id(.)}">
        <eCH0271_1:minimumValue><xsl:value-of select="normalize-space(gex:minimumValue/gco:Real)"/></eCH0271_1:minimumValue>
        <eCH0271_1:maximumValue><xsl:value-of select="normalize-space(gex:maximumValue/gco:Real)"/></eCH0271_1:maximumValue>
      </eCH0271_1:EX_VerticalExtent>
      <eCH0271_1:EX_ExtentverticalElement>
        <eCH0271_1:EX_Extent ili:ref="EXT_{$extTID}"/>
        <eCH0271_1:verticalElement ili:ref="VEXT_{generate-id(.)}"/>
      </eCH0271_1:EX_ExtentverticalElement>
    </xsl:for-each>
  </xsl:template>

  <!-- Generate EX_GeographicBoundingBox -->
  <xsl:template name="generate-bbox">
    <xsl:param name="elem"/>
    <xsl:variable name="bboxTID" select="generate-id($elem)"/>
    <eCH0271_1:EX_GeographicBoundingBox ili:tid="BBOX_{$bboxTID}">
      <xsl:if test="normalize-space($elem/gex:extentTypeCode/gco:Boolean) != ''">
        <eCH0271_1:extentTypeCode>
          <xsl:value-of select="normalize-space($elem/gex:extentTypeCode/gco:Boolean)"/>
        </eCH0271_1:extentTypeCode>
      </xsl:if>
      <eCH0271_1:westBoundLongitude>
        <xsl:value-of select="normalize-space($elem/gex:westBoundLongitude/gco:Decimal)"/>
      </eCH0271_1:westBoundLongitude>
      <eCH0271_1:eastBoundLongitude>
        <xsl:value-of select="normalize-space($elem/gex:eastBoundLongitude/gco:Decimal)"/>
      </eCH0271_1:eastBoundLongitude>
      <eCH0271_1:southBoundLatitude>
        <xsl:value-of select="normalize-space($elem/gex:southBoundLatitude/gco:Decimal)"/>
      </eCH0271_1:southBoundLatitude>
      <eCH0271_1:northBoundLatitude>
        <xsl:value-of select="normalize-space($elem/gex:northBoundLatitude/gco:Decimal)"/>
      </eCH0271_1:northBoundLatitude>
    </eCH0271_1:EX_GeographicBoundingBox>
  </xsl:template>

  <!-- Generate MD_Distribution with online resources and transfer options -->
  <xsl:template name="generate-distribution">
    <xsl:param name="elem"/>
    <xsl:variable name="distTID" select="generate-id($elem)"/>
    <!-- Generate CI_OnlineResource elements first -->
    <xsl:for-each select="$elem/mrd:transferOptions/mrd:MD_DigitalTransferOptions/mrd:onLine/cit:CI_OnlineResource">
      <xsl:call-template name="generate-online-resource">
        <xsl:with-param name="elem" select="."/>
      </xsl:call-template>
    </xsl:for-each>
    <!-- Generate MD_Distribution element with explicit closing tag (not self-closing) -->
    <eCH0271_1:MD_Distribution ili:tid="DIST_{$distTID}"></eCH0271_1:MD_Distribution>
    <!-- Distributors: contact (CI_Responsibility and its party) and order processes
         (distributor formats and transfer options are not converted) -->
    <xsl:for-each select="$elem/mrd:distributor/mrd:MD_Distributor">
      <xsl:variable name="dtorTID" select="generate-id(.)"/>
      <xsl:for-each select="mrd:distributorContact[1]">
        <xsl:variable name="partyElem" select="cit:CI_Responsibility/cit:party[1]"/>
        <xsl:if test="$partyElem">
          <xsl:call-template name="generate-organisation">
            <xsl:with-param name="elem" select="$partyElem"/>
          </xsl:call-template>
        </xsl:if>
        <xsl:call-template name="generate-responsibility">
          <xsl:with-param name="elem" select="."/>
        </xsl:call-template>
      </xsl:for-each>
      <eCH0271_1:MD_Distributor ili:tid="DTOR_{$dtorTID}">
        <xsl:for-each select="mrd:distributorContact[1][cit:CI_Responsibility]">
          <eCH0271_1:distributorContact ili:ref="RESP_{generate-id(.)}"/>
        </xsl:for-each>
      </eCH0271_1:MD_Distributor>
      <eCH0271_1:MD_Distributiondistributor>
        <eCH0271_1:distributor ili:ref="DTOR_{$dtorTID}"/>
        <eCH0271_1:MD_Distribution ili:ref="DIST_{$distTID}"/>
      </eCH0271_1:MD_Distributiondistributor>
      <xsl:for-each select="mrd:distributionOrderProcess/mrd:MD_StandardOrderProcess">
        <eCH0271_1:MD_StandardOrderProcess ili:tid="SOP_{generate-id(.)}">
          <xsl:if test="normalize-space(mrd:fees/gco:CharacterString) != ''">
            <eCH0271_1:fees><xsl:value-of select="normalize-space(mrd:fees/gco:CharacterString)"/></eCH0271_1:fees>
          </xsl:if>
        </eCH0271_1:MD_StandardOrderProcess>
        <eCH0271_1:distributionOrderProcessMD_Distributor>
          <eCH0271_1:distributionOrderProcess ili:ref="SOP_{generate-id(.)}"/>
          <eCH0271_1:MD_Distributor ili:ref="DTOR_{$dtorTID}"/>
        </eCH0271_1:distributionOrderProcessMD_Distributor>
      </xsl:for-each>
    </xsl:for-each>
  </xsl:template>

  <!-- Generate CI_OnlineResource -->
  <xsl:template name="generate-online-resource">
    <xsl:param name="elem"/>
    <!-- Optional TID of the SV_OperationMetadata this resource is the connect point of -->
    <xsl:param name="operationTID" as="xs:string?"/>
    <xsl:variable name="orTID" select="generate-id($elem)"/>
    <eCH0271_1:CI_OnlineResource ili:tid="OR_{$orTID}">
      <xsl:if test="$elem/cit:linkage/gco:CharacterString">
        <xsl:variable name="linkageUrl" select="normalize-space($elem/cit:linkage/gco:CharacterString)"/>
        <eCH0271_1:linkage>
          <Localisation_V2:MultilingualUri>
            <Localisation_V2:LocalisedText>
              <Localisation_V2:LocalisedUri>
                <Localisation_V2:Language>fr</Localisation_V2:Language>
                <Localisation_V2:Text><xsl:value-of select="$linkageUrl"/></Localisation_V2:Text>
              </Localisation_V2:LocalisedUri>
            </Localisation_V2:LocalisedText>
          </Localisation_V2:MultilingualUri>
        </eCH0271_1:linkage>
      </xsl:if>
      <xsl:if test="$elem/cit:protocol/gco:CharacterString">
        <eCH0271_1:protocol>
          <xsl:value-of select="normalize-space($elem/cit:protocol/gco:CharacterString)"/>
        </eCH0271_1:protocol>
      </xsl:if>
      <xsl:if test="$elem/cit:function/cit:CI_OnLineFunctionCode/@codeListValue | $elem/cit:function/cit:CI_OnLineFunctionCode/text()">
        <eCH0271_1:function>
          <xsl:value-of select="normalize-space(($elem/cit:function/cit:CI_OnLineFunctionCode/@codeListValue | $elem/cit:function/cit:CI_OnLineFunctionCode/text())[1])"/>
        </eCH0271_1:function>
      </xsl:if>
      <xsl:if test="$elem/cit:description/gco:CharacterString">
        <xsl:variable name="orDesc" select="normalize-space($elem/cit:description/gco:CharacterString)"/>
        <eCH0271_1:description>
          <Localisation_V2:MultilingualMText>
            <Localisation_V2:LocalisedText>
              <Localisation_V2:LocalisedMText>
                <Localisation_V2:Language>fr</Localisation_V2:Language>
                <Localisation_V2:Text><xsl:value-of select="$orDesc"/></Localisation_V2:Text>
              </Localisation_V2:LocalisedMText>
            </Localisation_V2:LocalisedText>
          </Localisation_V2:MultilingualMText>
        </eCH0271_1:description>
      </xsl:if>
      <xsl:if test="$elem/cit:name/gco:CharacterString">
        <xsl:variable name="orName" select="normalize-space($elem/cit:name/gco:CharacterString)"/>
        <eCH0271_1:name>
          <Localisation_V2:MultilingualMText>
            <Localisation_V2:LocalisedText>
              <Localisation_V2:LocalisedMText>
                <Localisation_V2:Language>fr</Localisation_V2:Language>
                <Localisation_V2:Text><xsl:value-of select="$orName"/></Localisation_V2:Text>
              </Localisation_V2:LocalisedMText>
            </Localisation_V2:LocalisedText>
          </Localisation_V2:MultilingualMText>
        </eCH0271_1:name>
      </xsl:if>
      <xsl:if test="$operationTID">
        <eCH0271_1:SV_OperationMetadata ili:ref="{$operationTID}"/>
      </xsl:if>
    </eCH0271_1:CI_OnlineResource>
  </xsl:template>

  <!-- Generate CHE_MD_Legislation -->
  <xsl:template name="generate-legislation">
    <xsl:param name="elem"/>
    <xsl:variable name="legTID" select="generate-id($elem)"/>
    <!-- Check if this is CHE_MD_Legislation -->
    <xsl:if test="$elem/self::che:CHE_MD_Legislation">
      <eCH0271_1:CHE_MD_Legislation ili:tid="LEG_{$legTID}">
        <!-- Extract country from lan:CountryCode -->
        <xsl:if test="$elem/che:country/lan:CountryCode">
          <eCH0271_1:country>
            <xsl:choose>
              <xsl:when test="$elem/che:country/lan:CountryCode/@codeListValue = 'CH'">
                <xsl:text>CHE</xsl:text>
              </xsl:when>
              <xsl:when test="$elem/che:country/lan:CountryCode/@codeListValue">
                <xsl:value-of select="normalize-space($elem/che:country/lan:CountryCode/@codeListValue)"/>
              </xsl:when>
              <xsl:otherwise>
                <xsl:value-of select="normalize-space($elem/che:country/lan:CountryCode/text())"/>
              </xsl:otherwise>
            </xsl:choose>
          </eCH0271_1:country>
        </xsl:if>
        <!-- Extract language (ISO 639-2 in ISO CHE, ISO 639-1 in eCH-0271) -->
        <xsl:for-each select="$elem/che:language/lan:LanguageCode">
          <eCH0271_1:language>
            <xsl:value-of select="f271:iso639-1((@codeListValue, text())[normalize-space() != ''][1])"/>
          </eCH0271_1:language>
        </xsl:for-each>
        <!-- Extract legislationType (ISO-CHE 'other' is eCH-0271 otherLegalProvision) -->
        <xsl:for-each select="$elem/che:legislationType/che:CHE_CI_LegislationTypeCode">
          <eCH0271_1:legislationType>
            <xsl:value-of select="normalize-space(if (@codeListValue) then @codeListValue else text())"/>
          </eCH0271_1:legislationType>
        </xsl:for-each>
        <!-- Extract internalReference -->
        <xsl:for-each select="$elem/che:internalReference/gco:CharacterString">
          <eCH0271_1:internalReference>
            <xsl:value-of select="normalize-space()"/>
          </eCH0271_1:internalReference>
        </xsl:for-each>
        <!-- Extract legislationLevel (CHE_MD_LevelCode) -->
        <xsl:for-each select="$elem/che:legislationLevel/che:CHE_MD_LevelCode">
          <eCH0271_1:legislationLevel>
            <xsl:value-of select="normalize-space(if (@codeListValue) then @codeListValue else text())"/>
          </eCH0271_1:legislationLevel>
        </xsl:for-each>
        <!-- Extract legislationAcronym (0..1) -->
        <xsl:if test="normalize-space($elem/che:legislationAcronym/gco:CharacterString) != ''">
          <eCH0271_1:legislationAcronym>
            <xsl:value-of select="normalize-space($elem/che:legislationAcronym/gco:CharacterString)"/>
          </eCH0271_1:legislationAcronym>
        </xsl:if>
        <!-- Generate legislationCitation reference -->
        <xsl:if test="$elem/che:legislationCitation/cit:CI_Citation">
          <xsl:variable name="citTID" select="generate-id($elem/che:legislationCitation/cit:CI_Citation)"/>
          <eCH0271_1:legislationCitation ili:ref="CIT_{$citTID}"/>
        </xsl:if>
      </eCH0271_1:CHE_MD_Legislation>
    </xsl:if>
  </xsl:template>

  <!-- Generate CI_Contact (empty shell) -->
  <xsl:template name="generate-contact">
    <xsl:param name="elem"/>
    <xsl:variable name="contactTID" select="generate-id($elem)"/>
    <eCH0271_1:CI_Contact ili:tid="CONTACT_{$contactTID}">
      <!-- Contact properties are not directly included in eCH0271 CI_Contact element -->
    </eCH0271_1:CI_Contact>
  </xsl:template>

  <!-- Generate CI_Address -->
  <xsl:template name="generate-address">
    <xsl:param name="elem"/>
    <xsl:variable name="addressTID" select="generate-id($elem)"/>
    <eCH0271_1:CI_Address ili:tid="ADDR_{$addressTID}">
      <xsl:if test="$elem/cit:deliveryPoint/gco:CharacterString">
        <eCH0271_1:deliveryPoint>
          <xsl:value-of select="normalize-space($elem/cit:deliveryPoint/gco:CharacterString)"/>
        </eCH0271_1:deliveryPoint>
      </xsl:if>
      <xsl:if test="$elem/cit:city/gco:CharacterString">
        <eCH0271_1:city>
          <xsl:value-of select="normalize-space($elem/cit:city/gco:CharacterString)"/>
        </eCH0271_1:city>
      </xsl:if>
      <xsl:if test="$elem/cit:administrativeArea/gco:CharacterString">
        <eCH0271_1:administrativeArea>
          <xsl:value-of select="normalize-space($elem/cit:administrativeArea/gco:CharacterString)"/>
        </eCH0271_1:administrativeArea>
      </xsl:if>
      <xsl:if test="$elem/cit:postalCode/gco:CharacterString">
        <eCH0271_1:postalCode>
          <xsl:value-of select="normalize-space($elem/cit:postalCode/gco:CharacterString)"/>
        </eCH0271_1:postalCode>
      </xsl:if>
      <xsl:if test="$elem/cit:country/gco:CharacterString">
        <eCH0271_1:country>
          <xsl:choose>
            <xsl:when test="normalize-space($elem/cit:country/gco:CharacterString) = 'CH'">CHE</xsl:when>
            <xsl:otherwise><xsl:value-of select="normalize-space($elem/cit:country/gco:CharacterString)"/></xsl:otherwise>
          </xsl:choose>
        </eCH0271_1:country>
      </xsl:if>
      <xsl:if test="$elem/cit:electronicMailAddress/gco:CharacterString">
        <eCH0271_1:electronicMailAddress>
          <xsl:value-of select="normalize-space($elem/cit:electronicMailAddress/gco:CharacterString)"/>
        </eCH0271_1:electronicMailAddress>
      </xsl:if>
    </eCH0271_1:CI_Address>
  </xsl:template>

  <!-- Generate CHE_MD_MaintenanceInformation -->
  <xsl:template name="generate-maintenance-info">
    <xsl:param name="elem"/>
    <xsl:variable name="rmTID" select="generate-id($elem)"/>
    <eCH0271_1:CHE_MD_MaintenanceInformation ili:tid="RM_{$rmTID}">
      <xsl:if test="$elem/mmi:maintenanceAndUpdateFrequency/mmi:MD_MaintenanceFrequencyCode">
        <eCH0271_1:maintenanceAndUpdateFrequency>
          <xsl:value-of select="normalize-space(($elem/mmi:maintenanceAndUpdateFrequency/mmi:MD_MaintenanceFrequencyCode/@codeListValue | $elem/mmi:maintenanceAndUpdateFrequency/mmi:MD_MaintenanceFrequencyCode/text())[1])"/>
        </eCH0271_1:maintenanceAndUpdateFrequency>
      </xsl:if>
      <xsl:if test="$elem/mmi:maintenanceNote/gco:CharacterString">
        <eCH0271_1:maintenanceNote>
          <xsl:value-of select="normalize-space($elem/mmi:maintenanceNote/gco:CharacterString)"/>
        </eCH0271_1:maintenanceNote>
      </xsl:if>
    </eCH0271_1:CHE_MD_MaintenanceInformation>
    <!-- che:appraisal: nested in ISO CHE, a separate object referencing
         its CHE_MD_MaintenanceInformation in eCH-0271 -->
    <xsl:for-each select="$elem/che:appraisal/che:CHE_MD_Appraisal_AAP">
      <xsl:call-template name="generate-appraisal">
        <xsl:with-param name="elem" select="."/>
        <xsl:with-param name="rmTID" select="$rmTID"/>
      </xsl:call-template>
    </xsl:for-each>
  </xsl:template>

  <!-- Generate CHE_MD_Appraisal_AAP -->
  <xsl:template name="generate-appraisal">
    <xsl:param name="elem"/>
    <xsl:param name="rmTID"/>
    <eCH0271_1:CHE_MD_Appraisal_AAP ili:tid="AAP_{generate-id($elem)}">
      <xsl:for-each select="$elem/che:durationOfConservation/gco:Integer">
        <eCH0271_1:durationOfConservation>
          <xsl:value-of select="normalize-space()"/>
        </eCH0271_1:durationOfConservation>
      </xsl:for-each>
      <xsl:for-each select="$elem/che:commentOnDurationOfConservation">
        <eCH0271_1:commentOnDurationOfConservation>
          <xsl:value-of select="normalize-space((gco:CharacterString, .//lan:LocalisedCharacterString)[normalize-space() != ''][1])"/>
        </eCH0271_1:commentOnDurationOfConservation>
      </xsl:for-each>
      <xsl:for-each select="$elem/che:appraisalOfArchivalValue/che:CHE_AppraisalOfArchivalValueCode">
        <eCH0271_1:appraisalOfArchivalValue>
          <xsl:value-of select="normalize-space(if (@codeListValue) then @codeListValue else text())"/>
        </eCH0271_1:appraisalOfArchivalValue>
      </xsl:for-each>
      <xsl:for-each select="$elem/che:reasonForArchivingValue/che:CHE_ReasonForArchivingValueCode">
        <eCH0271_1:reasonForArchivingValue>
          <xsl:value-of select="normalize-space(if (@codeListValue) then @codeListValue else text())"/>
        </eCH0271_1:reasonForArchivingValue>
      </xsl:for-each>
      <xsl:for-each select="$elem/che:commentOnArchivalValue">
        <eCH0271_1:commentOnArchivalValue>
          <xsl:value-of select="normalize-space((gco:CharacterString, .//lan:LocalisedCharacterString)[normalize-space() != ''][1])"/>
        </eCH0271_1:commentOnArchivalValue>
      </xsl:for-each>
      <eCH0271_1:CHE_MD_MaintenanceInformation ili:ref="RM_{$rmTID}"/>
    </eCH0271_1:CHE_MD_Appraisal_AAP>
  </xsl:template>

  <!-- Generate MD_BrowseGraphic -->
  <xsl:template name="generate-browse-graphic">
    <xsl:param name="elem"/>
    <xsl:variable name="goTID" select="generate-id($elem)"/>
    <eCH0271_1:MD_BrowseGraphic ili:tid="GO_{$goTID}">
      <xsl:if test="$elem/mcc:fileName/gco:CharacterString">
        <eCH0271_1:fileName>
          <xsl:value-of select="normalize-space($elem/mcc:fileName/gco:CharacterString)"/>
        </eCH0271_1:fileName>
      </xsl:if>
      <xsl:if test="normalize-space($elem/mcc:fileType/gco:CharacterString) != ''">
        <eCH0271_1:fileType>
          <xsl:value-of select="normalize-space($elem/mcc:fileType/gco:CharacterString)"/>
        </eCH0271_1:fileType>
      </xsl:if>
      <xsl:if test="$elem/mcc:fileDescription/gco:CharacterString">
        <eCH0271_1:fileDescription>
          <xsl:value-of select="normalize-space($elem/mcc:fileDescription/gco:CharacterString)"/>
        </eCH0271_1:fileDescription>
      </xsl:if>
    </eCH0271_1:MD_BrowseGraphic>
  </xsl:template>

  <!-- Generate MD_LegalConstraints -->
  <xsl:template name="generate-legal-constraints">
    <xsl:param name="elem"/>
    <xsl:variable name="rcTID" select="generate-id($elem)"/>
    <eCH0271_1:CHE_MD_LegalConstraints ili:tid="RC_{$rcTID}">
      <xsl:if test="$elem/mco:useLimitation/gco:CharacterString">
        <eCH0271_1:useLimitation>
          <Localisation_V2:MultilingualMText>
            <Localisation_V2:LocalisedText>
              <Localisation_V2:LocalisedMText>
                <Localisation_V2:Language>fr</Localisation_V2:Language>
                <Localisation_V2:Text><xsl:value-of select="normalize-space($elem/mco:useLimitation/gco:CharacterString)"/></Localisation_V2:Text>
              </Localisation_V2:LocalisedMText>
            </Localisation_V2:LocalisedText>
          </Localisation_V2:MultilingualMText>
        </eCH0271_1:useLimitation>
      </xsl:if>
      <xsl:if test="$elem/mco:accessConstraints/mco:MD_RestrictionCode">
        <eCH0271_1:accessConstraints>
          <xsl:value-of select="normalize-space(($elem/mco:accessConstraints/mco:MD_RestrictionCode/@codeListValue | $elem/mco:accessConstraints/mco:MD_RestrictionCode/text())[1])"/>
        </eCH0271_1:accessConstraints>
      </xsl:if>
      <xsl:if test="$elem/mco:useConstraints/mco:MD_RestrictionCode">
        <eCH0271_1:useConstraints>
          <xsl:value-of select="normalize-space(($elem/mco:useConstraints/mco:MD_RestrictionCode/@codeListValue | $elem/mco:useConstraints/mco:MD_RestrictionCode/text())[1])"/>
        </eCH0271_1:useConstraints>
      </xsl:if>
      <xsl:if test="$elem/mco:otherConstraints/gco:CharacterString">
        <xsl:variable name="otherCons" select="normalize-space($elem/mco:otherConstraints/gco:CharacterString)"/>
        <eCH0271_1:otherConstraints>
          <Localisation_V2:MultilingualMText>
            <Localisation_V2:LocalisedText>
              <Localisation_V2:LocalisedMText>
                <Localisation_V2:Language>fr</Localisation_V2:Language>
                <Localisation_V2:Text><xsl:value-of select="$otherCons"/></Localisation_V2:Text>
              </Localisation_V2:LocalisedMText>
            </Localisation_V2:LocalisedText>
          </Localisation_V2:MultilingualMText>
        </eCH0271_1:otherConstraints>
      </xsl:if>
    </eCH0271_1:CHE_MD_LegalConstraints>
  </xsl:template>

  <!-- Generate PT_Locale (for defaultLocale in DataIdentification) -->
  <xsl:template name="generate-default-locale">
    <xsl:param name="elem"/>
    <eCH0271_1:PT_Locale>
      <xsl:if test="$elem/lan:language/lan:LanguageCode">
        <eCH0271_1:language>
          <xsl:choose>
            <xsl:when test="normalize-space(($elem/lan:language/lan:LanguageCode/@codeListValue | $elem/lan:language/lan:LanguageCode/text())[1]) = 'fre'">fr</xsl:when>
            <xsl:otherwise><xsl:value-of select="normalize-space(($elem/lan:language/lan:LanguageCode/@codeListValue | $elem/lan:language/lan:LanguageCode/text())[1])"/></xsl:otherwise>
          </xsl:choose>
        </eCH0271_1:language>
      </xsl:if>
      <xsl:choose>
        <xsl:when test="$elem/lan:characterEncoding/lan:MD_CharacterSetCode and not($elem/lan:characterEncoding/lan:MD_CharacterSetCode/@gco:nilReason)">
          <eCH0271_1:characterEncoding>
            <xsl:value-of select="normalize-space(($elem/lan:characterEncoding/lan:MD_CharacterSetCode/@codeListValue | $elem/lan:characterEncoding/lan:MD_CharacterSetCode/text())[1])"/>
          </eCH0271_1:characterEncoding>
        </xsl:when>
        <xsl:otherwise>
          <!-- Default to utf8 if not specified or nil -->
          <eCH0271_1:characterEncoding>utf8</eCH0271_1:characterEncoding>
        </xsl:otherwise>
      </xsl:choose>
    </eCH0271_1:PT_Locale>
  </xsl:template>

  <!-- Generate CHE_MD_BasicGeodataInformation -->
  <xsl:template name="generate-basicgeodatainformation">
    <xsl:param name="elem"/>
    <eCH0271_1:CHE_MD_BasicGeodataInformation>
      <xsl:if test="$elem/che:CHE_MD_BasicGeodataInformation/che:basicGeodataID/gco:CharacterString">
        <eCH0271_1:basicGeodataID>
          <xsl:value-of select="normalize-space($elem/che:CHE_MD_BasicGeodataInformation/che:basicGeodataID/gco:CharacterString)"/>
        </eCH0271_1:basicGeodataID>
      </xsl:if>
      <xsl:if test="$elem/che:CHE_MD_BasicGeodataInformation/che:basicGeodataLegalLevel/che:CHE_MD_LevelCode">
        <eCH0271_1:basicGeodataLegalLevel>
          <xsl:value-of select="normalize-space(($elem/che:CHE_MD_BasicGeodataInformation/che:basicGeodataLegalLevel/che:CHE_MD_LevelCode/@codeListValue | $elem/che:CHE_MD_BasicGeodataInformation/che:basicGeodataLegalLevel/che:CHE_MD_LevelCode/text())[1])"/>
        </eCH0271_1:basicGeodataLegalLevel>
      </xsl:if>
      <xsl:for-each select="($elem/che:CHE_MD_BasicGeodataInformation/che:basicGeodataResponsibilityLevel/che:CHE_MD_LevelCode)[1]">
        <eCH0271_1:basicGeodataResponsibilityLevel>
          <xsl:value-of select="normalize-space((@codeListValue | text())[1])"/>
        </eCH0271_1:basicGeodataResponsibilityLevel>
      </xsl:for-each>
      <xsl:for-each select="($elem/che:CHE_MD_BasicGeodataInformation/che:basicGeodataAccessLevel/che:CHE_MD_BasicGeodataAccessLevelCode)[1]">
        <eCH0271_1:basicGeodataAccessLevel>
          <xsl:value-of select="normalize-space((@codeListValue | text())[1])"/>
        </eCH0271_1:basicGeodataAccessLevel>
      </xsl:for-each>
      <xsl:for-each select="$elem/che:CHE_MD_BasicGeodataInformation/che:basicGeodataType/che:CHE_MD_BasicGeodataTypeCode">
        <eCH0271_1:basicGeodataType>
          <xsl:value-of select="normalize-space((@codeListValue | text())[1])"/>
        </eCH0271_1:basicGeodataType>
      </xsl:for-each>
    </eCH0271_1:CHE_MD_BasicGeodataInformation>
  </xsl:template>

  <xsl:template match="text()|@*" priority="-10"/>
</xsl:stylesheet>
