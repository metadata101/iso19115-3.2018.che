<?xml version="1.0" encoding="UTF-8"?>
<!-- eCH-0271-XTF → ISO 19115-3:2018 CHE: PT_Locale mapping
     Handles language and character encoding information
     XSLT 2.0, Saxon HE 9.1+ compatible -->
<xsl:stylesheet version="2.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:ili="http://www.interlis.ch/xtf/2.4/INTERLIS"
  xmlns:eCH0271="http://www.interlis.ch/xtf/2.4/eCH0271"
  xmlns:lan="http://standards.iso.org/iso/19115/-3/lan/1.0"
  xmlns:gco="http://standards.iso.org/iso/19115/-3/gco/1.0"
  xmlns:f271="urn:ech0271-functions"
  exclude-result-prefixes="#all">

  <!-- ================================================================
       eCH0271:PT_Locale → lan:PT_Locale, for every locale of a record:
       metadata default and other locales (mdb:defaultLocale,
       mdb:otherLocale) and resource locales (mri:defaultLocale,
       mri:otherLocale). The caller writes the property element.
       withId: the metadata locales carry the id ('DE') that
       lan:LocalisedCharacterString/@locale ('#DE') refers to; the
       resource locales have none.
       ================================================================ -->
  <xsl:template match="eCH0271:PT_Locale" mode="locale">
    <xsl:param name="withId" as="xs:boolean" select="true()"/>
    <xsl:variable name="langCode" select="normalize-space(eCH0271:language)"/>
    <lan:PT_Locale>
      <xsl:if test="$withId">
        <xsl:attribute name="id" select="f271:locale-id($langCode)"/>
      </xsl:if>
      <lan:language>
        <xsl:call-template name="language-code">
          <xsl:with-param name="value" select="$langCode"/>
        </xsl:call-template>
      </lan:language>
      <xsl:if test="normalize-space(eCH0271:country) != ''">
        <lan:country>
          <xsl:call-template name="country-code-element">
            <xsl:with-param name="value" select="normalize-space(eCH0271:country)"/>
          </xsl:call-template>
        </lan:country>
      </xsl:if>
      <lan:characterEncoding>
        <xsl:call-template name="character-set-code">
          <xsl:with-param name="value" select="normalize-space(eCH0271:characterEncoding)"/>
        </xsl:call-template>
      </lan:characterEncoding>
    </lan:PT_Locale>
  </xsl:template>

  <!-- Generate lan:LanguageCode with codeList and codeListValue -->
  <xsl:template name="language-code">
    <xsl:param name="value" as="xs:string"/>
    <xsl:variable name="langCode" select="f271:iso639-2($value)"/>
    <lan:LanguageCode codeList="{$CL}LanguageCode" codeListValue="{$langCode}">
      <xsl:value-of select="$langCode"/>
    </lan:LanguageCode>
  </xsl:template>

  <!-- Generate lan:MD_CharacterSetCode with codeList and codeListValue -->
  <xsl:template name="character-set-code">
    <xsl:param name="value" as="xs:string"/>
    <lan:MD_CharacterSetCode codeList="{$CL}MD_CharacterSetCode" codeListValue="{$value}">
      <xsl:value-of select="$value"/>
    </lan:MD_CharacterSetCode>
  </xsl:template>

</xsl:stylesheet>
