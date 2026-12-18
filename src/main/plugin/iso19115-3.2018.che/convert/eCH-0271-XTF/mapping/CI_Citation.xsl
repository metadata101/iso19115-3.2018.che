<?xml version="1.0" encoding="UTF-8"?>
<!-- eCH-0271-XTF → ISO 19115-3:2018 CHE: CI_Citation mapping
     Handles citation (title + alternateTitle + dates + identifiers + online resources) transformation -->
<xsl:stylesheet version="2.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:eCH0271="http://www.interlis.ch/xtf/2.4/eCH0271"
  xmlns:Localisation_V2="http://www.interlis.ch/xtf/2.4/Localisation_V2"
  xmlns:cit="http://standards.iso.org/iso/19115/-3/cit/2.0"
  xmlns:gco="http://standards.iso.org/iso/19115/-3/gco/1.0"
  xmlns:mcc="http://standards.iso.org/iso/19115/-3/mcc/1.0"
  xmlns:f271="urn:ech0271-functions"
  exclude-result-prefixes="#all">

  <!-- ================================================================
       citation: CI_Citation
       ================================================================ -->
  <xsl:template match="eCH0271:CI_Citation" mode="citation">
    <cit:CI_Citation>
      <xsl:choose>
        <xsl:when test="f271:has-value(eCH0271:title)">
          <cit:title>
            <xsl:apply-templates select="eCH0271:title" mode="multilingual-text"/>
          </cit:title>
        </xsl:when>
        <xsl:otherwise>
          <!-- cit:title is mandatory -->
          <cit:title gco:nilReason="missing"/>
        </xsl:otherwise>
      </xsl:choose>
      <xsl:if test="f271:has-value(eCH0271:alternateTitle)">
        <cit:alternateTitle>
          <xsl:apply-templates select="eCH0271:alternateTitle" mode="multilingual-text"/>
        </cit:alternateTitle>
      </xsl:if>
      <xsl:for-each select="f271:related(., 'CI_Date', 'date')">
        <cit:date>
          <xsl:apply-templates select="." mode="date"/>
        </cit:date>
      </xsl:for-each>
      <xsl:if test="normalize-space(eCH0271:edition) != ''">
        <cit:edition>
          <gco:CharacterString>
            <xsl:value-of select="normalize-space(eCH0271:edition)"/>
          </gco:CharacterString>
        </cit:edition>
      </xsl:if>
      <xsl:for-each select="f271:related(., 'MD_Identifier', 'identifier')[eCH0271:code]">
        <cit:identifier>
          <mcc:MD_Identifier>
            <mcc:code>
              <xsl:apply-templates select="eCH0271:code" mode="multilingual-text"/>
            </mcc:code>
            <xsl:if test="normalize-space(eCH0271:codeSpace) != ''">
              <mcc:codeSpace>
                <gco:CharacterString>
                  <xsl:value-of select="normalize-space(eCH0271:codeSpace)"/>
                </gco:CharacterString>
              </mcc:codeSpace>
            </xsl:if>
          </mcc:MD_Identifier>
        </cit:identifier>
      </xsl:for-each>
      <xsl:for-each select="f271:related(., 'CI_OnlineResource', 'onlineResource', 'CI_Citation')">
        <cit:onlineResource>
          <xsl:call-template name="f271:CI_OnlineResource">
            <xsl:with-param name="orRecord" select="."/>
          </xsl:call-template>
        </cit:onlineResource>
      </xsl:for-each>
    </cit:CI_Citation>
  </xsl:template>

</xsl:stylesheet>
