<?xml version="1.0" encoding="UTF-8"?>
<!-- eCH-0271-XTF → ISO 19115-3:2018 CHE: country code utilities
     XSLT 2.0. Calls java.util.Locale (reflexive Java extension functions),
     as GeoNetwork's Saxon 9.1 B allows: not supported by Saxon HE 9.2+. -->
<xsl:stylesheet version="2.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:Locale="java:java.util.Locale"
  xmlns:f271="urn:ech0271-functions"
  xmlns:lan="http://standards.iso.org/iso/19115/-3/lan/1.0"
  exclude-result-prefixes="#all">

  <!-- ISO 3166-1 alpha-2 codes known to the JDK, and their alpha-3 equivalent
       at the same position. Computed once per transformation. -->
  <xsl:variable name="f271:iso3166-alpha2" as="xs:string+"
    select="Locale:getISOCountries()"/>
  <xsl:variable name="f271:iso3166-alpha3" as="xs:string+"
    select="for $c in $f271:iso3166-alpha2 return Locale:getISO3Country(Locale:new('', $c))"/>

  <!-- ================================================================
       f271:iso3166-alpha2($country)
       ISO 3166-1 alpha-2 code of an eCH-0271 country code
       (InternationalCodes_V2.CountryCode_ISO3166_1, alpha-3: 'CHE' → 'CH',
       'LIE' → 'LI'), as used by lan:CountryCode, case insensitive.
       INTERLIS writes Andorra 'AND_' (AND is an INTERLIS keyword) → 'AD'.
       ANT (Netherlands Antilles), withdrawn from ISO 3166-1 in 2010 and
       unknown to the JDK, keeps its former alpha-2 code AN (ISO 3166-3).
       Any other value (already 2 letters or unknown) is returned
       upper-cased.
       ================================================================ -->
  <xsl:function name="f271:iso3166-alpha2" as="xs:string">
    <xsl:param name="country" as="xs:string?"/>
    <xsl:variable name="code" select="replace(upper-case(normalize-space($country)), '_$', '')"/>
    <xsl:sequence select="(if ($code = 'ANT') then 'AN' else (),
                           $f271:iso3166-alpha2[index-of($f271:iso3166-alpha3, $code)],
                           $code)[1]"/>
  </xsl:function>

  <!-- Generate lan:CountryCode with codeList and an ISO 3166-1 alpha-2 codeListValue -->
  <xsl:template name="country-code-element">
    <xsl:param name="value" as="xs:string"/>
    <lan:CountryCode codeList="{$CL}CountryCode" codeListValue="{f271:iso3166-alpha2($value)}"/>
  </xsl:template>

  <!-- ================================================================
       Country code converter: eCH-0271 (ISO 3166-1 alpha-3) → alpha-2
       ================================================================ -->
  <xsl:template name="country-code">
    <xsl:param name="value" as="xs:string"/>
    <xsl:value-of select="f271:iso3166-alpha2($value)"/>
  </xsl:template>

</xsl:stylesheet>
