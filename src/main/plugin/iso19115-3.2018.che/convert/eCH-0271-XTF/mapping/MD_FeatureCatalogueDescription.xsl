<?xml version="1.0" encoding="UTF-8"?>
<!-- eCH-0271-XTF → ISO 19115-3:2018 CHE: MD_FeatureCatalogueDescription mapping -->
<xsl:stylesheet version="2.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:eCH0271="http://www.interlis.ch/xtf/2.4/eCH0271"
  xmlns:f271="urn:ech0271-functions"
  xmlns:mdb="http://standards.iso.org/iso/19115/-3/mdb/2.0"
  xmlns:mrc="http://standards.iso.org/iso/19115/-3/mrc/2.0"
  exclude-result-prefixes="#all">

  <!-- ================================================================
       MD_FeatureCatalogueDescription → mdb:contentInfo
       The description references its MD_Metadata; its featureCatalogueCitation
       is a CI_Citation referencing the description (inverse reference).
       ================================================================ -->
  <xsl:template match="eCH0271:MD_FeatureCatalogueDescription" mode="feature-catalogue">
    <mdb:contentInfo>
      <mrc:MD_FeatureCatalogueDescription>
        <xsl:for-each select="f271:related(., 'CI_Citation', 'featureCatalogueCitation', 'MD_FeatureCatalogueDescription')">
          <mrc:featureCatalogueCitation>
            <xsl:apply-templates select="." mode="citation"/>
          </mrc:featureCatalogueCitation>
        </xsl:for-each>
      </mrc:MD_FeatureCatalogueDescription>
    </mdb:contentInfo>
  </xsl:template>

</xsl:stylesheet>
