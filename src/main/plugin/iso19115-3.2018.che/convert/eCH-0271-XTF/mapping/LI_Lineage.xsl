<?xml version="1.0" encoding="UTF-8"?>
<!-- eCH-0271-XTF → ISO 19115-3:2018 CHE: LI_Lineage mapping
     XSLT 2.0, Saxon HE 9.1+ compatible -->
<xsl:stylesheet version="2.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:eCH0271="http://www.interlis.ch/xtf/2.4/eCH0271"
  xmlns:f271="urn:ech0271-functions"
  xmlns:mcc="http://standards.iso.org/iso/19115/-3/mcc/1.0"
  xmlns:mdb="http://standards.iso.org/iso/19115/-3/mdb/2.0"
  xmlns:mrl="http://standards.iso.org/iso/19115/-3/mrl/2.0"
  exclude-result-prefixes="#all">

  <!-- ================================================================
       LI_Lineage → mdb:resourceLineage
       ================================================================ -->
  <xsl:template match="eCH0271:LI_Lineage" mode="lineage">
    <mdb:resourceLineage>
      <mrl:LI_Lineage>
        <xsl:if test="f271:has-value(eCH0271:statement)">
          <mrl:statement>
            <xsl:apply-templates select="eCH0271:statement" mode="multilingual-text"/>
          </mrl:statement>
        </xsl:if>
        <!-- source: sourceLI_Lineage association -->
        <xsl:for-each select="f271:related(., 'LI_Source', 'source', 'LI_Lineage')">
          <mrl:source>
            <xsl:apply-templates select="." mode="lineage-source"/>
          </mrl:source>
        </xsl:for-each>
      </mrl:LI_Lineage>
    </mdb:resourceLineage>
  </xsl:template>

  <!-- ================================================================
       LI_Source: description and scope (the MD_Scope references its LI_Source)
       ================================================================ -->
  <xsl:template match="eCH0271:LI_Source" mode="lineage-source">
    <mrl:LI_Source>
      <xsl:if test="f271:has-value(eCH0271:description)">
        <mrl:description>
          <xsl:apply-templates select="eCH0271:description" mode="multilingual-text"/>
        </mrl:description>
      </xsl:if>
      <xsl:for-each select="f271:related(., 'MD_Scope', 'scope', 'LI_Source')[1]">
        <mrl:scope>
          <xsl:apply-templates select="." mode="scope"/>
        </mrl:scope>
      </xsl:for-each>
    </mrl:LI_Source>
  </xsl:template>

  <!-- ================================================================
       MD_Scope: level and optional extent (EX_Extent reference)
       ================================================================ -->
  <xsl:template match="eCH0271:MD_Scope" mode="scope">
    <mcc:MD_Scope>
      <mcc:level>
        <xsl:call-template name="scope-code">
          <xsl:with-param name="value" select="normalize-space(eCH0271:level)"/>
        </xsl:call-template>
      </mcc:level>
      <xsl:for-each select="f271:related(., 'EX_Extent', 'extent')">
        <mcc:extent>
          <xsl:apply-templates select="." mode="extent"/>
        </mcc:extent>
      </xsl:for-each>
    </mcc:MD_Scope>
  </xsl:template>

</xsl:stylesheet>
