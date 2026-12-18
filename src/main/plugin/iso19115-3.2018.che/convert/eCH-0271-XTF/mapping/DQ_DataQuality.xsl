<?xml version="1.0" encoding="UTF-8"?>
<!-- eCH-0271-XTF → ISO 19115-3:2018 CHE: DQ_DataQuality mapping (ISO 19157-2 mdq)
     Data quality scope and reports (quality elements with conformance results)
     XSLT 2.0, Saxon HE 9.1+ compatible -->
<xsl:stylesheet version="2.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:eCH0271="http://www.interlis.ch/xtf/2.4/eCH0271"
  xmlns:f271="urn:ech0271-functions"
  xmlns:gco="http://standards.iso.org/iso/19115/-3/gco/1.0"
  xmlns:mdb="http://standards.iso.org/iso/19115/-3/mdb/2.0"
  xmlns:mdq="http://standards.iso.org/iso/19157/-2/mdq/1.0"
  exclude-result-prefixes="#all">

  <!-- ================================================================
       DQ_DataQuality → mdb:dataQualityInfo/mdq:DQ_DataQuality
       scope: MD_Scope reference (mandatory);
       report: reportDQ_DataQuality association (at least one in ISO)
       ================================================================ -->
  <xsl:template match="eCH0271:DQ_DataQuality" mode="data-quality">
    <mdb:dataQualityInfo>
      <mdq:DQ_DataQuality>
        <xsl:variable name="scope" select="f271:related(., 'MD_Scope', 'scope')[1]"/>
        <xsl:choose>
          <xsl:when test="$scope">
            <mdq:scope>
              <xsl:apply-templates select="$scope" mode="scope"/>
            </mdq:scope>
          </xsl:when>
          <xsl:otherwise>
            <mdq:scope gco:nilReason="missing"/>
          </xsl:otherwise>
        </xsl:choose>
        <xsl:variable name="reports"
          select="f271:related(., ('QualityElement', 'DQ_LogicalConsistency', 'DQ_DomainConsistency'), 'report', 'DQ_Quality')"/>
        <xsl:for-each select="$reports">
          <mdq:report>
            <xsl:apply-templates select="." mode="quality-element"/>
          </mdq:report>
        </xsl:for-each>
        <xsl:if test="empty($reports)">
          <mdq:report gco:nilReason="missing"/>
        </xsl:if>
      </mdq:DQ_DataQuality>
    </mdb:dataQualityInfo>
  </xsl:template>

  <!-- ================================================================
       Quality element: eCH-0271 has no attribute on QualityElement,
       DQ_LogicalConsistency and DQ_DomainConsistency; ISO only has concrete
       logical consistency subclasses, so all are mapped to DQ_DomainConsistency.
       result: QualityResult/DQ_ConformanceResult referencing the element
       (at least one in ISO)
       ================================================================ -->
  <xsl:template match="eCH0271:QualityElement | eCH0271:DQ_LogicalConsistency | eCH0271:DQ_DomainConsistency"
                mode="quality-element">
    <mdq:DQ_DomainConsistency>
      <xsl:variable name="results"
        select="f271:related(., 'DQ_ConformanceResult', 'result', 'DQ_Element')"/>
      <xsl:for-each select="$results">
        <mdq:result>
          <xsl:apply-templates select="." mode="conformance-result"/>
        </mdq:result>
      </xsl:for-each>
      <xsl:if test="empty($results)">
        <mdq:result gco:nilReason="missing"/>
      </xsl:if>
    </mdq:DQ_DomainConsistency>
  </xsl:template>

  <!-- ================================================================
       DQ_ConformanceResult: specification (the CI_Citation references the
       result; mandatory in ISO), explanation, pass
       ================================================================ -->
  <xsl:template match="eCH0271:DQ_ConformanceResult" mode="conformance-result">
    <mdq:DQ_ConformanceResult>
      <xsl:variable name="specification"
        select="f271:related(., 'CI_Citation', 'specification', 'DQ_ConformanceResult')[1]"/>
      <xsl:choose>
        <xsl:when test="$specification">
          <mdq:specification>
            <xsl:apply-templates select="$specification" mode="citation"/>
          </mdq:specification>
        </xsl:when>
        <xsl:otherwise>
          <mdq:specification gco:nilReason="missing"/>
        </xsl:otherwise>
      </xsl:choose>
      <xsl:if test="normalize-space(eCH0271:explanation) != ''">
        <mdq:explanation>
          <gco:CharacterString>
            <xsl:value-of select="normalize-space(eCH0271:explanation)"/>
          </gco:CharacterString>
        </mdq:explanation>
      </xsl:if>
      <xsl:choose>
        <xsl:when test="f271:has-value(eCH0271:pass)">
          <mdq:pass>
            <gco:Boolean>
              <xsl:value-of select="normalize-space(eCH0271:pass)"/>
            </gco:Boolean>
          </mdq:pass>
        </xsl:when>
        <xsl:otherwise>
          <!-- mdq:pass is mandatory -->
          <mdq:pass gco:nilReason="missing"/>
        </xsl:otherwise>
      </xsl:choose>
    </mdq:DQ_ConformanceResult>
  </xsl:template>

</xsl:stylesheet>
