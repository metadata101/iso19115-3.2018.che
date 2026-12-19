<?xml version="1.0" encoding="UTF-8"?>
<!-- eCH-0271-XTF → ISO 19115-3:2018 CHE: eCH-0271 rules checked on a converted record
     The eCH-0271 INTERLIS model and XSD do not express these rules of the norm
     (eCH-0271 V1.1.0). The conversion carries over what the XTF says and never
     repairs it: a record that breaks one of these rules cannot give a record
     that follows the norm, so the conversion fails.
     XSLT 2.0, Saxon HE 9.1+ compatible -->
<xsl:stylesheet version="2.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:che="http://geocat.ch/che"
  xmlns:gco="http://standards.iso.org/iso/19115/-3/gco/1.0"
  xmlns:lan="http://standards.iso.org/iso/19115/-3/lan/1.0"
  xmlns:mcc="http://standards.iso.org/iso/19115/-3/mcc/1.0"
  xmlns:mdb="http://standards.iso.org/iso/19115/-3/mdb/2.0"
  xmlns:ili="http://www.interlis.ch/xtf/2.4/INTERLIS"
  exclude-result-prefixes="#all">

  <!-- ================================================================
       check-empty-values: stops the conversion when the XTF holds an empty
       value (an element without child, reference or text, e.g.
       <city></city> or a localised Text with no text). The XTF schema
       accepts it, but ISO has no empty value: leaving it out or writing a
       nilReason loses the difference between an empty and an absent value,
       so the record could not be converted back to the same XTF. Each
       empty value is reported as: object TID (or association), path.
       ================================================================ -->
  <xsl:template name="check-empty-values">
    <xsl:param name="basket" as="element()"/>
    <xsl:variable name="empty"
      select="$basket//*[not(*)][not(@ili:ref)][not(@ili:tid)][normalize-space() = '']"/>
    <xsl:if test="exists($empty)">
      <xsl:message terminate="yes"
        select="string-join((
                  concat('eCH-0271 XTF with ', count($empty), ' empty value(s): ISO has no empty value,',
                         ' so the record could not be converted back to the same XTF.',
                         ' Remove these elements or give them a value:'),
                  for $e in $empty return
                    concat('  - ',
                           (($e/ancestor::*[@ili:tid])[last()]/@ili:tid,
                            local-name($e/ancestor::*[parent::* is $basket]))[1],
                           ': ',
                           string-join(($e/ancestor-or-self::*[ancestor::*[parent::* is $basket]])
                                         [not(local-name() = ('MultilingualText', 'MultilingualMText',
                                                              'LocalisedText', 'LocalisedMText',
                                                              'MultilingualUri', 'LocalisedUri'))]
                                         /local-name(), '/'),
                           for $l in $e/../*[local-name() = 'Language'] return concat(' (', $l, ')'))),
                  '&#10;')"/>
    </xsl:if>
  </xsl:template>

  <!-- ================================================================
       check-norm: returns the converted record unchanged, or stops the
       conversion when it breaks row 446: the locale of a
       LocalisedCharacterString is mandatory: each language of a localised
       text ('#DE') must be a PT_Locale of the record (defaultLocale or
       otherLocale).
       ================================================================ -->
  <xsl:template match="che:CHE_MD_Metadata" mode="check-norm">
    <xsl:variable name="record"
      select="concat('eCH-0271 not followed by the record ',
                     (normalize-space(mdb:metadataIdentifier[1]/*/mcc:code/gco:CharacterString), '(no identifier)')[. != ''][1],
                     ': ')"/>

    <xsl:variable name="declared"
      select="(mdb:defaultLocale | mdb:otherLocale)/lan:PT_Locale/@id"/>
    <xsl:variable name="undeclared" as="xs:string*">
      <xsl:perform-sort
        select="distinct-values(.//lan:LocalisedCharacterString/@locale/substring-after(., '#'))
                  [not(. = $declared)]">
        <xsl:sort select="."/>
      </xsl:perform-sort>
    </xsl:variable>
    <xsl:if test="exists($undeclared)">
      <xsl:message terminate="yes"
        select="concat($record, 'language(s) ', string-join($undeclared, ', '),
                       ' used by localised texts but not declared as defaultLocale or otherLocale',
                       ' (eCH-0271 V1.1.0, row 446).')"/>
    </xsl:if>

    <xsl:copy-of select="."/>
  </xsl:template>

</xsl:stylesheet>
