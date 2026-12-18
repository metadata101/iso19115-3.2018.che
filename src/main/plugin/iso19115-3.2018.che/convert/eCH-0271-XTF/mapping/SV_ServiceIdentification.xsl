<?xml version="1.0" encoding="UTF-8"?>
<!-- eCH-0271-XTF → ISO 19115-3:2018 CHE: SV_ServiceIdentification mapping
     Service identification (shared MD_Identification properties + service
     type, access properties, standards, operations and operated datasets)
     XSLT 2.0, Saxon HE 9.1+ compatible -->
<xsl:stylesheet version="2.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:ili="http://www.interlis.ch/xtf/2.4/INTERLIS"
  xmlns:eCH0271="http://www.interlis.ch/xtf/2.4/eCH0271"
  xmlns:f271="urn:ech0271-functions"
  xmlns:gco="http://standards.iso.org/iso/19115/-3/gco/1.0"
  xmlns:mdb="http://standards.iso.org/iso/19115/-3/mdb/2.0"
  xmlns:mrd="http://standards.iso.org/iso/19115/-3/mrd/1.0"
  xmlns:srv="http://standards.iso.org/iso/19115/-3/srv/2.0"
  exclude-result-prefixes="#all">

  <!-- ================================================================
       SV_ServiceIdentification → mdb:identificationInfo/srv:SV_ServiceIdentification
       ================================================================ -->
  <xsl:template match="eCH0271:SV_ServiceIdentification" mode="data-id">
    <mdb:identificationInfo>
      <srv:SV_ServiceIdentification>
        <!-- MD_Identification properties shared with CHE_MD_DataIdentification -->
        <xsl:call-template name="md-identification-common"/>

        <!-- serviceType: gml_CodeType (code, optional codeSpace) → gco:ScopedName -->
        <!-- srv:serviceType is mandatory: without a code it is missing -->
        <xsl:variable name="serviceType" select="eCH0271:serviceType/eCH0271:gml_CodeType"/>
        <xsl:choose>
          <xsl:when test="f271:has-value($serviceType/eCH0271:code)">
            <srv:serviceType>
              <gco:ScopedName>
                <xsl:if test="normalize-space($serviceType/eCH0271:codeSpace) != ''">
                  <xsl:attribute name="codeSpace" select="normalize-space($serviceType/eCH0271:codeSpace)"/>
                </xsl:if>
                <xsl:value-of select="normalize-space($serviceType/eCH0271:code)"/>
              </gco:ScopedName>
            </srv:serviceType>
          </xsl:when>
          <xsl:otherwise>
            <srv:serviceType gco:nilReason="missing"/>
          </xsl:otherwise>
        </xsl:choose>

        <xsl:for-each select="eCH0271:serviceTypeVersion[normalize-space() != '']">
          <srv:serviceTypeVersion>
            <gco:CharacterString>
              <xsl:value-of select="normalize-space()"/>
            </gco:CharacterString>
          </srv:serviceTypeVersion>
        </xsl:for-each>

        <!-- accessProperties: the MD_StandardOrderProcess references its service -->
        <xsl:for-each select="f271:related(., 'MD_StandardOrderProcess', 'accessProperties', 'SV_ServiceIdentification')[1]">
          <srv:accessProperties>
            <xsl:apply-templates select="." mode="order-process"/>
          </srv:accessProperties>
        </xsl:for-each>

        <!-- serviceStandard: the CI_Citation references its service -->
        <xsl:for-each select="f271:related(., 'CI_Citation', 'serviceStandard', 'SV_ServiceIdentification')">
          <srv:serviceStandard>
            <xsl:apply-templates select="." mode="citation"/>
          </srv:serviceStandard>
        </xsl:for-each>

        <!-- containsOperations: containsOperationsSV_ServiceIdentification association -->
        <xsl:for-each select="f271:related(., 'SV_OperationMetadata', 'containsOperations', 'SV_ServiceIdentification')">
          <srv:containsOperations>
            <xsl:apply-templates select="." mode="operation"/>
          </srv:containsOperations>
        </xsl:for-each>

        <!-- operatesOn: SV_ServiceIdentificationoperatesOn association -->
        <xsl:for-each select="f271:related(., ('CHE_MD_DataIdentification', 'MD_DataIdentification'), 'operatesOn', 'SV_ServiceIdentification')">
          <xsl:call-template name="operates-on"/>
        </xsl:for-each>
      </srv:SV_ServiceIdentification>
    </mdb:identificationInfo>
  </xsl:template>

  <!-- ================================================================
       SV_OperationMetadata: name, platforms, description, connect points
       (CI_OnlineResource referencing the operation; mandatory in ISO)
       ================================================================ -->
  <xsl:template match="eCH0271:SV_OperationMetadata" mode="operation">
    <srv:SV_OperationMetadata>
      <srv:operationName>
        <gco:CharacterString>
          <xsl:value-of select="normalize-space(eCH0271:operationName)"/>
        </gco:CharacterString>
      </srv:operationName>
      <xsl:for-each select="eCH0271:distributedComputingPlatform[normalize-space() != '']">
        <srv:distributedComputingPlatform>
          <srv:DCPList codeList="{$CL}DCPList" codeListValue="{normalize-space()}"/>
        </srv:distributedComputingPlatform>
      </xsl:for-each>
      <xsl:if test="f271:has-value(eCH0271:operationDescription)">
        <srv:operationDescription>
          <xsl:apply-templates select="eCH0271:operationDescription" mode="multilingual-text"/>
        </srv:operationDescription>
      </xsl:if>
      <xsl:variable name="connectPoints" select="f271:related(., 'CI_OnlineResource', 'connectPoint', 'SV_OperationMetadata')"/>
      <xsl:for-each select="$connectPoints">
        <srv:connectPoint>
          <xsl:call-template name="f271:CI_OnlineResource">
            <xsl:with-param name="orRecord" select="."/>
          </xsl:call-template>
        </srv:connectPoint>
      </xsl:for-each>
      <xsl:if test="empty($connectPoints)">
        <srv:connectPoint gco:nilReason="missing"/>
      </xsl:if>
    </srv:SV_OperationMetadata>
  </xsl:template>

  <!-- ================================================================
       operatesOn: reference (uuidref) to the operated dataset's metadata
       identifier when known, else the dataset identification itself
       ================================================================ -->
  <xsl:template name="operates-on">
    <xsl:variable name="datasetMetadata"
      select="f271:related(., ('CHE_MD_Metadata', 'MD_Metadata'), 'MD_Metadata', 'identificationInfo')[1]"/>
    <xsl:variable name="datasetUuid"
      select="f271:identifier-code($datasetMetadata/f271:related(., 'MD_Identifier', 'metadataIdentifier')[1])"/>
    <xsl:choose>
      <xsl:when test="$datasetUuid != ''">
        <srv:operatesOn uuidref="{$datasetUuid}"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:variable name="identificationInfo">
          <xsl:apply-templates select="." mode="data-id"/>
        </xsl:variable>
        <srv:operatesOn>
          <xsl:copy-of select="$identificationInfo/*/*"/>
        </srv:operatesOn>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

</xsl:stylesheet>
