<?xml version="1.0" encoding="UTF-8"?>
<!-- eCH0271 XTF 2.4 → ISO 19115-3:2018 CHE
     Converts INTERLIS metadata format to modern ISO standard
     XSLT 2.0, Saxon HE 9.1+ compatible -->
<xsl:stylesheet version="2.0"
  xmlns:xsl  ="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs   ="http://www.w3.org/2001/XMLSchema"
  xmlns:ili  ="http://www.interlis.ch/xtf/2.4/INTERLIS"
  xmlns:eCH0271="http://www.interlis.ch/xtf/2.4/eCH0271"
  xmlns:f271 ="urn:ech0271-functions"
  xmlns:che  ="http://geocat.ch/che"
  xmlns:cat  ="http://standards.iso.org/iso/19115/-3/cat/1.0"
  xmlns:cit  ="http://standards.iso.org/iso/19115/-3/cit/2.0"
  xmlns:gco  ="http://standards.iso.org/iso/19115/-3/gco/1.0"
  xmlns:gcx  ="http://standards.iso.org/iso/19115/-3/gcx/1.0"
  xmlns:gex  ="http://standards.iso.org/iso/19115/-3/gex/1.0"
  xmlns:gfc  ="http://standards.iso.org/iso/19110/gfc/1.1"
  xmlns:gml  ="http://www.opengis.net/gml/3.2"
  xmlns:lan  ="http://standards.iso.org/iso/19115/-3/lan/1.0"
  xmlns:mac  ="http://standards.iso.org/iso/19115/-3/mac/2.0"
  xmlns:mcc  ="http://standards.iso.org/iso/19115/-3/mcc/1.0"
  xmlns:mco  ="http://standards.iso.org/iso/19115/-3/mco/1.0"
  xmlns:md1  ="http://standards.iso.org/iso/19115/-3/md1/2.0"
  xmlns:md2  ="http://standards.iso.org/iso/19115/-3/md2/2.0"
  xmlns:mda  ="http://standards.iso.org/iso/19115/-3/mda/2.0"
  xmlns:mdb  ="http://standards.iso.org/iso/19115/-3/mdb/2.0"
  xmlns:mds  ="http://standards.iso.org/iso/19115/-3/mds/2.0"
  xmlns:mdt  ="http://standards.iso.org/iso/19115/-3/mdt/2.0"
  xmlns:mdq  ="http://standards.iso.org/iso/19157/-2/mdq/1.0"
  xmlns:dqm  ="http://standards.iso.org/iso/19157/-2/dqm/1.0"
  xmlns:mex  ="http://standards.iso.org/iso/19115/-3/mex/1.0"
  xmlns:mrc  ="http://standards.iso.org/iso/19115/-3/mrc/2.0"
  xmlns:mrd  ="http://standards.iso.org/iso/19115/-3/mrd/1.0"
  xmlns:mri  ="http://standards.iso.org/iso/19115/-3/mri/1.0"
  xmlns:mmi  ="http://standards.iso.org/iso/19115/-3/mmi/1.0"
  xmlns:mrl  ="http://standards.iso.org/iso/19115/-3/mrl/2.0"
  xmlns:mrs  ="http://standards.iso.org/iso/19115/-3/mrs/1.0"
  xmlns:msr  ="http://standards.iso.org/iso/19115/-3/msr/2.0"
  xmlns:srv  ="http://standards.iso.org/iso/19115/-3/srv/2.0"
  xmlns:xsi  ="http://www.w3.org/2001/XMLSchema-instance"
  exclude-result-prefixes="#all">

  <xsl:import href="../ISO19139/utility/create19115-3Namespaces.xsl"/>

  <xsl:output method="xml" version="1.0" encoding="UTF-8" indent="yes"/>
  <xsl:strip-space elements="*"/>

  <!-- ================================================================
       Modular mapping files — XTF 2.4 compatible versions -->
  <!-- Root metadata structure -->
  <xsl:include href="mapping/CHE_MD_Metadata.xsl"/>
  <!-- Data identification (title, abstract, extent, maintenance) -->
  <xsl:include href="mapping/CHE_MD_DataIdentification.xsl"/>
  <!-- Service identification (service type, operations, operated datasets) -->
  <xsl:include href="mapping/SV_ServiceIdentification.xsl"/>
  <!-- Data quality (scope and domain consistency reports) -->
  <xsl:include href="mapping/DQ_DataQuality.xsl"/>
  <!-- Citation handling (with date resolution) -->
  <xsl:include href="mapping/CI_Citation.xsl"/>
  <!-- Date information (citation, creation, modification dates) -->
  <xsl:include href="mapping/CI_Date.xsl"/>
  <!-- Contact and responsibility information -->
  <xsl:include href="mapping/CI_Responsibility.xsl"/>
  <!-- Identifiers and metadata scope -->
  <xsl:include href="mapping/CI_Identifier.xsl"/>
  <!-- Language and locale information -->
  <xsl:include href="mapping/PT_Locale.xsl"/>
  <!-- Resource maintenance (frequency codes, notes) -->
  <xsl:include href="mapping/CHE_MD_MaintenanceInformation.xsl"/>
  <xsl:include href="mapping/CHE_MD_Appraisal_AAP.xsl"/>
  <!-- Descriptive keywords, grouped by thesaurus -->
  <xsl:include href="mapping/MD_Keywords.xsl"/>
  <!-- Feature catalogue descriptions (content info) -->
  <xsl:include href="mapping/MD_FeatureCatalogueDescription.xsl"/>
  <!-- Distribution and online resources -->
  <xsl:include href="mapping/MD_Distribution.xsl"/>
  <!-- Geographic and temporal extent -->
  <xsl:include href="mapping/EX_Extent.xsl"/>
  <!-- Resource lineage -->
  <xsl:include href="mapping/LI_Lineage.xsl"/>
  <!-- Utility templates -->
  <xsl:include href="utility/multilingual-text.xsl"/>
  <xsl:include href="utility/references.xsl"/>
  <xsl:include href="utility/languages.xsl"/>
  <xsl:include href="utility/countries.xsl"/>
  <xsl:include href="utility/norm-checks.xsl"/>

  <!-- Optional UUID override -->
  <xsl:param name="uuid" as="xs:string?"/>

  <!-- Plugin codelists (MD_RestrictionCode values), by default
       loc/eng/codelists.xml of this plugin, resolved against this stylesheet -->
  <xsl:param name="codelistsUri" as="xs:string"
    select="resolve-uri('../../loc/eng/codelists.xml', static-base-uri())"/>

  <!-- Keys for reference resolution -->
  <xsl:key name="byTID"
    match="/ili:transfer/ili:datasection/eCH0271:eCH0271//*[@ili:tid]"
    use="@ili:tid"/>

  <!-- ISO codelist base URLs -->
  <xsl:variable name="CL"
    select="'https://standards.iso.org/iso/19115/resources/Codelists/cat/codelists.xml#'"/>

  <xsl:template match="/">
    <!-- Locate the eCH0271.eCH0271 basket (XTF 2.4 format). -->
    <xsl:variable name="basket"
      select="/ili:transfer/ili:datasection/eCH0271:eCH0271[1]"/>

    <!--
      IMPORTANT: This XSLT may be applied to:
      1. eCH0271 XTF files (source format) → transformation needed
      2. CHE_MD_Metadata XML files (MEF v2 import) → pass through

      When GeoNetwork imports MEF v2 ZIP, it may auto-detect schema and
      apply this XSLT to metadata.xml files. Those contain CHE XML, not XTF,
      so $basket will be empty. In that case, pass through the input unchanged.
    -->
    <xsl:choose>
      <xsl:when test="not($basket)">
        <!-- Not an XTF (e.g. CHE XML from a MEF import): copy it unchanged -->
        <xsl:copy-of select="node()"/>
      </xsl:when>
      <xsl:otherwise>
        <!-- Input IS XTF INTERLIS format → perform eCH0271 → CHE transformation -->
        <xsl:variable name="mdRecords"
          select="$basket/eCH0271:CHE_MD_Metadata"/>

        <xsl:if test="not($mdRecords)">
          <xsl:message terminate="yes">
            ERROR: No eCH0271:CHE_MD_Metadata records found in the eCH0271 basket.
          </xsl:message>
        </xsl:if>

        <!-- Without the restriction codes, a code would be written as a
             free text constraint: fail instead -->
        <xsl:if test="empty($restrictionCodes)">
          <xsl:message terminate="yes">
            ERROR: No mco:MD_RestrictionCode entries in <xsl:value-of select="$codelistsUri"/>.
          </xsl:message>
        </xsl:if>

        <!-- An empty value cannot round-trip: fail before converting -->
        <xsl:call-template name="check-empty-values">
          <xsl:with-param name="basket" select="$basket"/>
        </xsl:call-template>

        <!-- Handle single vs multiple metadata records
             
             WORKFLOW A - Single record: returns CHE_MD_Metadata (can be imported via XSLT transform)
             WORKFLOW B - Multiple records: returns <root> wrapper (Java handles via MEF v2)
        -->
        <xsl:choose>
          <xsl:when test="count($mdRecords) = 1">
            <!-- Single record: return unwrapped CHE_MD_Metadata -->
            <xsl:call-template name="convert-records">
              <xsl:with-param name="records" select="$mdRecords"/>
            </xsl:call-template>
          </xsl:when>
          <xsl:otherwise>
            <!-- Multiple records: wrap in temporary root container (Java will handle) -->
            <root>
              <xsl:call-template name="convert-records">
                <xsl:with-param name="records" select="$mdRecords"/>
              </xsl:call-template>
            </root>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- Convert each record with its own default language (tunnel parameter
       read by the multilingual-text mode), then check the eCH-0271 rules the
       XTF schema does not express (utility/norm-checks.xsl): the conversion
       fails rather than repairs a record that breaks them -->
  <xsl:template name="convert-records">
    <xsl:param name="records" as="element()*"/>
    <xsl:for-each select="$records">
      <xsl:variable name="record">
        <xsl:apply-templates select="." mode="md-metadata">
          <xsl:with-param name="mdDefaultLanguage" select="f271:md-language(.)" tunnel="yes"/>
        </xsl:apply-templates>
      </xsl:variable>
      <xsl:apply-templates select="$record/*" mode="check-norm"/>
    </xsl:for-each>
  </xsl:template>
</xsl:stylesheet>
