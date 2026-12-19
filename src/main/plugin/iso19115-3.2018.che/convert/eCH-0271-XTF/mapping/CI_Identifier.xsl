<?xml version="1.0" encoding="UTF-8"?>
<!-- eCH-0271-XTF → ISO 19115-3:2018 CHE: CI_Identifier mapping
     Handles metadata and scope identifiers
     XSLT 2.0, Saxon HE 9.1+ compatible -->
<xsl:stylesheet version="2.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:ili="http://www.interlis.ch/xtf/2.4/INTERLIS"
  xmlns:eCH0271="http://www.interlis.ch/xtf/2.4/eCH0271"
  xmlns:mdb="http://standards.iso.org/iso/19115/-3/mdb/2.0"
  xmlns:mcc="http://standards.iso.org/iso/19115/-3/mcc/1.0"
  xmlns:gco="http://standards.iso.org/iso/19115/-3/gco/1.0"
  xmlns:f271="urn:ech0271-functions"
  exclude-result-prefixes="#all">

  <!-- ================================================================
       metadataIdentifier processor: the MD_Identifier of a record
       ================================================================ -->
  <xsl:template match="eCH0271:MD_Identifier" mode="identifier">
    <mdb:metadataIdentifier>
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
    </mdb:metadataIdentifier>
  </xsl:template>

  <!-- MD_MetadataScope object (resolved from a MD_MetadatametadataScope association) -->
  <xsl:template match="eCH0271:MD_MetadataScope" mode="metadata-scope">
    <mdb:metadataScope>
      <mdb:MD_MetadataScope>
        <mdb:resourceScope>
          <xsl:call-template name="scope-code">
            <xsl:with-param name="value" select="normalize-space(eCH0271:resourceScope)"/>
          </xsl:call-template>
        </mdb:resourceScope>
        <xsl:if test="f271:has-value(eCH0271:name)">
          <mdb:name>
            <gco:CharacterString>
              <xsl:value-of select="normalize-space(eCH0271:name)"/>
            </gco:CharacterString>
          </mdb:name>
        </xsl:if>
      </mdb:MD_MetadataScope>
    </mdb:metadataScope>
  </xsl:template>

  <!-- Generate mcc:MD_ScopeCode with codeList and codeListValue -->
  <xsl:template name="scope-code">
    <xsl:param name="value" as="xs:string"/>
    <mcc:MD_ScopeCode codeList="{$CL}MD_ScopeCode" codeListValue="{$value}">
      <xsl:value-of select="$value"/>
    </mcc:MD_ScopeCode>
  </xsl:template>

</xsl:stylesheet>
