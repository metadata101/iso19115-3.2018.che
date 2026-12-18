<?xml version="1.0" encoding="UTF-8"?>
<!-- eCH0271 → ISO 19115-3:2018 CHE distribution mapping
     Transforms: MD_Distribution, MD_DigitalTransferOptions, CI_OnlineResource, MD_Format
     Linked objects are selected with f271:related, so nested structures,
     ili:ref references in either direction and association objects are
     handled the same way. -->
<xsl:stylesheet version="2.0"
  xmlns:xsl  ="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs   ="http://www.w3.org/2001/XMLSchema"
  xmlns:ili  ="http://www.interlis.ch/xtf/2.4/INTERLIS"
  xmlns:eCH0271="http://www.interlis.ch/xtf/2.4/eCH0271"
  xmlns:f271 ="urn:ech0271-functions"
  xmlns:cit  ="http://standards.iso.org/iso/19115/-3/cit/2.0"
  xmlns:gco  ="http://standards.iso.org/iso/19115/-3/gco/1.0"
  xmlns:lan  ="http://standards.iso.org/iso/19115/-3/lan/1.0"
  xmlns:mcc  ="http://standards.iso.org/iso/19115/-3/mcc/1.0"
  xmlns:mdb  ="http://standards.iso.org/iso/19115/-3/mdb/2.0"
  xmlns:mrd  ="http://standards.iso.org/iso/19115/-3/mrd/1.0"
  xmlns:xsi  ="http://www.w3.org/2001/XMLSchema-instance"
  exclude-result-prefixes="#all">

  <!-- MD_Distribution → mdb:distributionInfo -->
  <xsl:template match="eCH0271:MD_Distribution" mode="distribution">
    <mdb:distributionInfo>
      <mrd:MD_Distribution>
        <!-- distributionFormat: MD_DistributiondistributionFormat association
             or distributionFormat reference -->
        <xsl:for-each select="f271:related(., 'MD_Format', 'distributionFormat')">
          <mrd:distributionFormat>
            <xsl:apply-templates select="." mode="format"/>
          </mrd:distributionFormat>
        </xsl:for-each>

        <!-- distributor: MD_Distributiondistributor association -->
        <xsl:for-each select="f271:related(., 'MD_Distributor', 'distributor', 'MD_Distribution')">
          <mrd:distributor>
            <xsl:apply-templates select="." mode="distributor"/>
          </mrd:distributor>
        </xsl:for-each>

        <!-- transferOptions: MD_DigitalTransferOptions/MD_Distribution/@ili:ref
             (inverse role), transferOptions reference or association -->
        <xsl:for-each select="f271:related(., 'MD_DigitalTransferOptions', 'transferOptions', 'MD_Distribution')">
          <mrd:transferOptions>
            <xsl:apply-templates select="." mode="transfer-options"/>
          </mrd:transferOptions>
        </xsl:for-each>
      </mrd:MD_Distribution>
    </mdb:distributionInfo>
  </xsl:template>

  <!-- MD_Distributor: contact (CI_Responsibility reference), order process,
       formats and transfer options (associations) -->
  <xsl:template match="eCH0271:MD_Distributor" mode="distributor">
    <mrd:MD_Distributor>
      <xsl:for-each select="f271:related(., 'CI_Responsibility', 'distributorContact')[1]">
        <mrd:distributorContact>
          <xsl:apply-templates select="." mode="responsibility"/>
        </mrd:distributorContact>
      </xsl:for-each>
      <xsl:for-each select="f271:related(., 'MD_StandardOrderProcess', 'distributionOrderProcess', 'MD_Distributor')">
        <mrd:distributionOrderProcess>
          <xsl:apply-templates select="." mode="order-process"/>
        </mrd:distributionOrderProcess>
      </xsl:for-each>
      <xsl:for-each select="f271:related(., 'MD_Format', 'distributorFormat', 'formatDistributor')">
        <mrd:distributorFormat>
          <xsl:apply-templates select="." mode="format"/>
        </mrd:distributorFormat>
      </xsl:for-each>
      <xsl:for-each select="f271:related(., 'MD_DigitalTransferOptions', 'distributorTransferOptions', 'MD_Distributor')">
        <mrd:distributorTransferOptions>
          <xsl:apply-templates select="." mode="transfer-options"/>
        </mrd:distributorTransferOptions>
      </xsl:for-each>
    </mrd:MD_Distributor>
  </xsl:template>

  <!-- MD_StandardOrderProcess (distributor order process or service access properties) -->
  <xsl:template match="eCH0271:MD_StandardOrderProcess" mode="order-process">
    <mrd:MD_StandardOrderProcess>
      <xsl:if test="normalize-space(eCH0271:fees) != ''">
        <mrd:fees>
          <gco:CharacterString>
            <xsl:value-of select="normalize-space(eCH0271:fees)"/>
          </gco:CharacterString>
        </mrd:fees>
      </xsl:if>
    </mrd:MD_StandardOrderProcess>
  </xsl:template>

  <!-- MD_DigitalTransferOptions -->
  <xsl:template match="eCH0271:MD_DigitalTransferOptions" mode="transfer-options">
    <mrd:MD_DigitalTransferOptions>
      <!-- transferSize (MB) -->
      <xsl:if test="normalize-space(eCH0271:transferSize) != ''">
        <mrd:transferSize>
          <gco:Real>
            <xsl:value-of select="normalize-space(eCH0271:transferSize)"/>
          </gco:Real>
        </mrd:transferSize>
      </xsl:if>
      <!-- onLine: CI_OnlineResource/MD_DigitalTransferOptions/@ili:ref
           (inverse role), onLine reference or association -->
      <xsl:for-each select="f271:related(., 'CI_OnlineResource', 'onLine', 'MD_DigitalTransferOptions')">
        <mrd:onLine>
          <xsl:call-template name="f271:CI_OnlineResource">
            <xsl:with-param name="orRecord" select="."/>
          </xsl:call-template>
        </mrd:onLine>
      </xsl:for-each>
    </mrd:MD_DigitalTransferOptions>
  </xsl:template>

  <!-- CI_OnlineResource (also used for contact online resources) -->
  <xsl:template name="f271:CI_OnlineResource">
    <xsl:param name="orRecord" as="element()"/>

    <cit:CI_OnlineResource>
      <!-- Mandatory cit:linkage : plain text URL or MultilingualUri. -->
      <xsl:choose>
        <xsl:when test="f271:has-value($orRecord/eCH0271:linkage)">
          <cit:linkage>
            <xsl:apply-templates select="$orRecord/eCH0271:linkage" mode="multilingual-text"/>
          </cit:linkage>
        </xsl:when>
        <xsl:otherwise>
          <cit:linkage gco:nilReason="missing"/>
        </xsl:otherwise>
      </xsl:choose>

      <!-- protocol -->
      <xsl:if test="normalize-space($orRecord/eCH0271:protocol) != ''">
        <cit:protocol>
          <gco:CharacterString>
            <xsl:value-of select="normalize-space($orRecord/eCH0271:protocol)"/>
          </gco:CharacterString>
        </cit:protocol>
      </xsl:if>

      <!-- name (inline MultilingualMText) -->
      <xsl:if test="f271:has-value($orRecord/eCH0271:name)">
        <cit:name>
          <xsl:apply-templates select="$orRecord/eCH0271:name" mode="multilingual-text"/>
        </cit:name>
      </xsl:if>

      <!-- description (inline MultilingualMText) -->
      <xsl:if test="f271:has-value($orRecord/eCH0271:description)">
        <cit:description>
          <xsl:apply-templates select="$orRecord/eCH0271:description" mode="multilingual-text"/>
        </cit:description>
      </xsl:if>

      <!-- function (CI_OnLineFunctionCode) -->
      <xsl:if test="normalize-space($orRecord/eCH0271:function) != ''">
        <cit:function>
          <cit:CI_OnLineFunctionCode codeList="{$CL}CI_OnLineFunctionCode" codeListValue="{normalize-space($orRecord/eCH0271:function)}">
            <xsl:value-of select="normalize-space($orRecord/eCH0271:function)"/>
          </cit:CI_OnLineFunctionCode>
        </cit:function>
      </xsl:if>
    </cit:CI_OnlineResource>
  </xsl:template>

  <!-- MD_Format: formatSpecificationCitation is a CI_Citation reference -->
  <xsl:template match="eCH0271:MD_Format" mode="format">
    <mrd:MD_Format>
      <xsl:for-each select="f271:related(., 'CI_Citation', 'formatSpecificationCitation')">
        <mrd:formatSpecificationCitation>
          <xsl:apply-templates select="." mode="citation"/>
        </mrd:formatSpecificationCitation>
      </xsl:for-each>
      <xsl:if test="normalize-space(eCH0271:amendmentNumber) != ''">
        <mrd:amendmentNumber>
          <gco:CharacterString>
            <xsl:value-of select="normalize-space(eCH0271:amendmentNumber)"/>
          </gco:CharacterString>
        </mrd:amendmentNumber>
      </xsl:if>
    </mrd:MD_Format>
  </xsl:template>

</xsl:stylesheet>
