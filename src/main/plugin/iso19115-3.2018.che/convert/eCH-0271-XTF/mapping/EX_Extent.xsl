<?xml version="1.0" encoding="UTF-8"?>
<!-- eCH0271 → ISO 19115-3:2018 CHE extent mapping
     Transforms: EX_Extent, EX_GeographicBoundingBox, EX_BoundingPolygon,
     EX_TemporalExtent, EX_VerticalExtent -->
<xsl:stylesheet version="2.0"
  xmlns:xsl  ="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs   ="http://www.w3.org/2001/XMLSchema"
  xmlns:ili  ="http://www.interlis.ch/xtf/2.4/INTERLIS"
  xmlns:eCH0271="http://www.interlis.ch/xtf/2.4/eCH0271"
  xmlns:Localisation_V2="http://www.interlis.ch/xtf/2.4/Localisation_V2"
  xmlns:geom ="http://www.interlis.ch/geometry/1.0"
  xmlns:f271 ="urn:ech0271-functions"
  xmlns:gex  ="http://standards.iso.org/iso/19115/-3/gex/1.0"
  xmlns:gco  ="http://standards.iso.org/iso/19115/-3/gco/1.0"
  xmlns:gml  ="http://www.opengis.net/gml/3.2"
  xmlns:xsi  ="http://www.w3.org/2001/XMLSchema-instance"
  exclude-result-prefixes="#all">

  <!-- ================================================================
       Mode-based EX_Extent template for CHE_MD_DataIdentification
       Direct processing of EX_Extent element
       ================================================================ -->
  <xsl:template match="eCH0271:EX_Extent" mode="extent">
    <gex:EX_Extent>
      <!-- description -->
      <xsl:if test="f271:has-value(eCH0271:description)">
        <gex:description>
          <xsl:apply-templates select="eCH0271:description" mode="multilingual-text"/>
        </gex:description>
      </xsl:if>

      <!-- geographicElement -->
      <xsl:for-each select="f271:related(., ('EX_GeographicBoundingBox', 'EX_BoundingPolygon'), 'geographicElement', 'EX_Extent')">
        <gex:geographicElement>
          <xsl:apply-templates select="." mode="geographic-element"/>
        </gex:geographicElement>
      </xsl:for-each>

      <!-- temporalElement: EX_ExtenttemporalElement association -->
      <xsl:for-each select="f271:related(., 'EX_TemporalExtent', 'temporalElement', 'EX_Extent')">
        <gex:temporalElement>
          <xsl:apply-templates select="." mode="temporal-extent"/>
        </gex:temporalElement>
      </xsl:for-each>

      <!-- verticalElement: EX_ExtentverticalElement association -->
      <xsl:for-each select="f271:related(., 'EX_VerticalExtent', 'verticalElement', 'EX_Extent')">
        <gex:verticalElement>
          <xsl:apply-templates select="." mode="vertical-extent"/>
        </gex:verticalElement>
      </xsl:for-each>
    </gex:EX_Extent>
  </xsl:template>

  <!-- ================================================================
       EX_TemporalExtent: TM_Primitive (begin, optional end) → gml:TimePeriod.
       A missing begin or end is an open period (indeterminatePosition="unknown").
       ================================================================ -->
  <xsl:template match="eCH0271:EX_TemporalExtent" mode="temporal-extent">
    <xsl:variable name="primitive" select="eCH0271:extent/eCH0271:TM_Primitive"/>
    <gex:EX_TemporalExtent>
      <gex:extent>
        <gml:TimePeriod gml:id="{concat('tp-', generate-id())}">
          <xsl:choose>
            <xsl:when test="normalize-space($primitive/eCH0271:begin) != ''">
              <gml:beginPosition>
                <xsl:value-of select="normalize-space($primitive/eCH0271:begin)"/>
              </gml:beginPosition>
            </xsl:when>
            <xsl:otherwise>
              <gml:beginPosition indeterminatePosition="unknown"/>
            </xsl:otherwise>
          </xsl:choose>
          <xsl:choose>
            <xsl:when test="normalize-space($primitive/eCH0271:end) != ''">
              <gml:endPosition>
                <xsl:value-of select="normalize-space($primitive/eCH0271:end)"/>
              </gml:endPosition>
            </xsl:when>
            <xsl:otherwise>
              <gml:endPosition indeterminatePosition="unknown"/>
            </xsl:otherwise>
          </xsl:choose>
        </gml:TimePeriod>
      </gex:extent>
    </gex:EX_TemporalExtent>
  </xsl:template>

  <!-- ================================================================
       EX_VerticalExtent: minimum/maximum value and optional vertical CRS
       (verticalCRSId: MD_ReferenceSystem reference or association)
       ================================================================ -->
  <xsl:template match="eCH0271:EX_VerticalExtent" mode="vertical-extent">
    <gex:EX_VerticalExtent>
      <gex:minimumValue>
        <gco:Real>
          <xsl:value-of select="normalize-space(eCH0271:minimumValue)"/>
        </gco:Real>
      </gex:minimumValue>
      <gex:maximumValue>
        <gco:Real>
          <xsl:value-of select="normalize-space(eCH0271:maximumValue)"/>
        </gco:Real>
      </gex:maximumValue>
      <xsl:for-each select="f271:related(., 'MD_ReferenceSystem', 'verticalCRSId')[1]">
        <!-- reuse the reference system mapping, without its mdb:referenceSystemInfo wrapper -->
        <xsl:variable name="referenceSystemInfo">
          <xsl:apply-templates select="." mode="reference-system"/>
        </xsl:variable>
        <gex:verticalCRSId>
          <xsl:copy-of select="$referenceSystemInfo/*/*"/>
        </gex:verticalCRSId>
      </xsl:for-each>
    </gex:EX_VerticalExtent>
  </xsl:template>

  <!-- ================================================================
       EX_GeographicBoundingBox element processing
       ================================================================ -->
  <xsl:template match="eCH0271:EX_GeographicBoundingBox" mode="geographic-element">
    <gex:EX_GeographicBoundingBox>
      <!-- extentTypeCode (optional) -->
      <xsl:if test="normalize-space(eCH0271:extentTypeCode) != ''">
        <gex:extentTypeCode>
          <gco:Boolean>
            <xsl:value-of select="normalize-space(eCH0271:extentTypeCode)"/>
          </gco:Boolean>
        </gex:extentTypeCode>
      </xsl:if>

      <!-- westBoundLongitude -->
      <xsl:variable name="west" select="normalize-space(eCH0271:westBoundLongitude)"/>
      <xsl:if test="$west != ''">
        <gex:westBoundLongitude>
          <gco:Decimal>
            <xsl:value-of select="$west"/>
          </gco:Decimal>
        </gex:westBoundLongitude>
      </xsl:if>

      <!-- eastBoundLongitude -->
      <xsl:variable name="east" select="normalize-space(eCH0271:eastBoundLongitude)"/>
      <xsl:if test="$east != ''">
        <gex:eastBoundLongitude>
          <gco:Decimal>
            <xsl:value-of select="$east"/>
          </gco:Decimal>
        </gex:eastBoundLongitude>
      </xsl:if>

      <!-- southBoundLatitude -->
      <xsl:variable name="south" select="normalize-space(eCH0271:southBoundLatitude)"/>
      <xsl:if test="$south != ''">
        <gex:southBoundLatitude>
          <gco:Decimal>
            <xsl:value-of select="$south"/>
          </gco:Decimal>
        </gex:southBoundLatitude>
      </xsl:if>

      <!-- northBoundLatitude -->
      <xsl:variable name="north" select="normalize-space(eCH0271:northBoundLatitude)"/>
      <xsl:if test="$north != ''">
        <gex:northBoundLatitude>
          <gco:Decimal>
            <xsl:value-of select="$north"/>
          </gco:Decimal>
        </gex:northBoundLatitude>
      </xsl:if>
    </gex:EX_GeographicBoundingBox>
  </xsl:template>

  <!-- ================================================================
       EX_BoundingPolygon: each GM_Object (one geom:surface) becomes a
       surfaceMember of a single gml:MultiSurface
       GM_Point is (longitude, latitude) in degrees: the MultiSurface
       declares CRS:84 (WGS 84 in longitude/latitude order), the value
       update-fixed-info.xsl uses for an empty srsName.
       ================================================================ -->
  <xsl:template match="eCH0271:EX_BoundingPolygon" mode="geographic-element">
    <gex:EX_BoundingPolygon>
      <xsl:if test="normalize-space(eCH0271:extentTypeCode) != ''">
        <gex:extentTypeCode>
          <gco:Boolean>
            <xsl:value-of select="normalize-space(eCH0271:extentTypeCode)"/>
          </gco:Boolean>
        </gex:extentTypeCode>
      </xsl:if>
      <gex:polygon>
        <gml:MultiSurface gml:id="{concat('ms-', generate-id())}" srsName="CRS:84">
          <xsl:for-each select="eCH0271:polygon/geom:surface">
            <gml:surfaceMember>
              <gml:Polygon gml:id="{concat('p-', generate-id())}">
                <xsl:for-each select="geom:exterior">
                  <gml:exterior>
                    <xsl:apply-templates select="." mode="linear-ring"/>
                  </gml:exterior>
                </xsl:for-each>
                <xsl:for-each select="geom:interior">
                  <gml:interior>
                    <xsl:apply-templates select="." mode="linear-ring"/>
                  </gml:interior>
                </xsl:for-each>
              </gml:Polygon>
            </gml:surfaceMember>
          </xsl:for-each>
        </gml:MultiSurface>
      </gex:polygon>
    </gex:EX_BoundingPolygon>
  </xsl:template>

  <!-- Boundary (one or more polylines) → gml:LinearRing. Polylines of a
       boundary follow each other, so the start point of each following
       polyline repeats the end point of the previous one and is skipped.
       An arc has no LinearRing equivalent: it is replaced by two straight
       segments through its intermediate point (a1, a2). -->
  <xsl:template match="geom:exterior | geom:interior" mode="linear-ring">
    <xsl:variable name="points" as="xs:string*">
      <xsl:for-each select="geom:polyline">
        <xsl:variable name="first" select="position() = 1"/>
        <xsl:for-each select="*[self::geom:coord or self::geom:arc]">
          <xsl:if test="self::geom:arc">
            <xsl:sequence select="concat(normalize-space(geom:a1), ' ', normalize-space(geom:a2))"/>
          </xsl:if>
          <xsl:if test="$first or position() > 1">
            <xsl:sequence select="concat(normalize-space(geom:c1), ' ', normalize-space(geom:c2))"/>
          </xsl:if>
        </xsl:for-each>
      </xsl:for-each>
    </xsl:variable>
    <gml:LinearRing>
      <gml:posList srsDimension="2">
        <xsl:value-of select="$points" separator=" "/>
      </gml:posList>
    </gml:LinearRing>
  </xsl:template>

</xsl:stylesheet>
