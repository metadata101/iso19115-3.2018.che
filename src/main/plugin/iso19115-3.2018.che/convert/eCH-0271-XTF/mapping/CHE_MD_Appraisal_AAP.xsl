<?xml version="1.0" encoding="UTF-8"?>
<!-- eCH-0271-XTF → ISO 19115-3:2018 CHE: CHE_MD_Appraisal_AAP mapping
     Archiving and retention planning (AAP) of a resource maintenance
     XSLT 2.0, Saxon HE 9.1+ compatible -->
<xsl:stylesheet version="2.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:eCH0271="http://www.interlis.ch/xtf/2.4/eCH0271"
  xmlns:che="http://geocat.ch/che"
  xmlns:gco="http://standards.iso.org/iso/19115/-3/gco/1.0"
  xmlns:f271="urn:ech0271-functions"
  exclude-result-prefixes="#all">

  <!-- ================================================================
       appraisal: CHE_MD_Appraisal_AAP → che:appraisal
       In the XTF, the AAP object references its CHE_MD_MaintenanceInformation;
       in ISO CHE, it is nested in che:CHE_MD_MaintenanceInformation.
       ================================================================ -->
  <xsl:template match="eCH0271:CHE_MD_Appraisal_AAP" mode="appraisal">
    <che:appraisal>
      <che:CHE_MD_Appraisal_AAP>
        <xsl:choose>
          <xsl:when test="f271:has-value(eCH0271:durationOfConservation)">
            <che:durationOfConservation>
              <gco:Integer>
                <xsl:value-of select="normalize-space(eCH0271:durationOfConservation)"/>
              </gco:Integer>
            </che:durationOfConservation>
          </xsl:when>
          <xsl:otherwise>
            <che:durationOfConservation gco:nilReason="missing"/>
          </xsl:otherwise>
        </xsl:choose>
        <xsl:if test="f271:has-value(eCH0271:commentOnDurationOfConservation)">
          <che:commentOnDurationOfConservation>
            <xsl:apply-templates select="eCH0271:commentOnDurationOfConservation" mode="multilingual-text"/>
          </che:commentOnDurationOfConservation>
        </xsl:if>
        <!-- che:appraisalOfArchivalValue is mandatory and takes no nilReason -->
        <che:appraisalOfArchivalValue>
          <che:CHE_AppraisalOfArchivalValueCode codeList="{$CL}CHE_AppraisalOfArchivalValueCode"
                                                codeListValue="{normalize-space(eCH0271:appraisalOfArchivalValue)}"/>
        </che:appraisalOfArchivalValue>
        <xsl:if test="f271:has-value(eCH0271:reasonForArchivingValue)">
          <che:reasonForArchivingValue>
            <che:CHE_ReasonForArchivingValueCode codeList="{$CL}CHE_ReasonForArchivingValueCode"
                                                 codeListValue="{normalize-space(eCH0271:reasonForArchivingValue)}"/>
          </che:reasonForArchivingValue>
        </xsl:if>
        <xsl:if test="f271:has-value(eCH0271:commentOnArchivalValue)">
          <che:commentOnArchivalValue>
            <xsl:apply-templates select="eCH0271:commentOnArchivalValue" mode="multilingual-text"/>
          </che:commentOnArchivalValue>
        </xsl:if>
      </che:CHE_MD_Appraisal_AAP>
    </che:appraisal>
  </xsl:template>

</xsl:stylesheet>
