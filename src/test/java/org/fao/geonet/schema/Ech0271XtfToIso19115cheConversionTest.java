package org.fao.geonet.schema;

import java.nio.file.Path;
import java.util.List;

import org.fao.geonet.utils.TransformerFactoryFactory;
import org.fao.geonet.utils.Xml;
import org.jdom.Element;

import static org.fao.geonet.schema.TestSupport.getResource;
import static org.fao.geonet.schema.TestSupport.getResourceInsideSchema;
import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

import org.junit.BeforeClass;
import org.junit.Test;

/**
 * Test for eCH0271 XTF 2.4 → ISO 19115-3:2018 CHE XML conversion.
 * 
 * Validates:
 * - Single record: XTF → CHE_MD_Metadata XML (WORKFLOW A)
 * - Multiple records: XTF → <root> wrapper (WORKFLOW B intermediate)
 * - Multiple records via MEF: XTF → MEF v2 ZIP for batch import
 */
public class Ech0271XtfToIso19115cheConversionTest {

    private static final boolean GENERATE_EXPECTED_FILE = false;

    @BeforeClass
    public static void initSaxon() {
        TransformerFactoryFactory.init("net.sf.saxon.TransformerFactoryImpl");
    }

    /**
     * Test: eCH0271 XTF 2.4 (drones_vd) → ISO 19115-3:2018 CHE XML
     * Validates correct XSLT transformation of single metadata record.
     */
    @Test
    public void convertDronesVdEch0271Xtf() throws Exception {
        transformToIsoCompareValidate("drones_vd");
    }

    /**
     * Test: eCH0271 XTF 2.4 (ConventionDesAlpesTousLesChamps) → ISO 19115-3:2018 CHE XML
     * Validates correct XSLT transformation of single metadata record.
     * This tests a real-world eCH-0271-XTF dataset about Alpine Convention.
     */
    @Test
    public void convertConventionDesAlpesTousLesChamps() throws Exception {
        transformToIsoCompareValidate("conventionDesAlpesTousLesChamps-eCH0271");
    }

    @Test
    public void convertSimpleTestEch0271Xtf() throws Exception {
        transformToIsoCompareValidate("eCH0271_simple_test");
    }

    /**
     * Links resolved with explicit roles: an individual linked to the organisation through
     * individualorganisation; a parent organisation linked through
     * CI_ResponsiblePartyparentinfo, whose cycle back to the child organisation is not
     * followed; a vertical extent verticalCRSId reusing the reference system mapping.
     */
    @Test
    public void convertLinksTestEch0271Xtf() throws Exception {
        String actual = Xml.getString(transformToIsoCompareValidate("eCH0271_links_test"));

        assertTrue("individualorganisation member expected", actual.contains("Anna Muster"));
        assertTrue("parent organisation expected",
                actual.matches("(?s).*<che:parentOrganisation>\\s*<cit:CI_Responsibility>.*codeListValue=\"owner\".*Eidgenössisches Departement VBS.*</che:parentOrganisation>.*"));
        assertFalse("parentinfo cycle back to the child organisation must not be followed",
                actual.contains("codeListValue=\"custodian\""));
        assertTrue("vertical CRS expected", actual.matches("(?s).*<gex:verticalCRSId>\\s*<mrs:MD_ReferenceSystem>.*EPSG:5728.*</gex:verticalCRSId>.*"));
    }

    @Test
    public void convertServiceTestEch0271Xtf() throws Exception {
        transformToIsoCompareValidate("eCH0271_service_test");
    }

    /**
     * Test: service record and the dataset record it operates on in one XTF.
     * Two records give a root wrapper; operatesOn references the dataset metadata uuid.
     */
    @Test
    public void convertServiceWithOperatedDatasetEch0271Xtf() throws Exception {
        String testFileRoot = "eCH0271_service_operated_dataset";
        Element transformed = transform(testFileRoot);

        assertEquals("Expected root wrapper, got: " + transformed.getName(), "root", transformed.getName());
        @SuppressWarnings("unchecked")
        List<Element> records = transformed.getChildren();
        assertEquals(2, records.size());

        TestSupport.assertGeneratedDataByteMatchExpected(
                "ech0271-xtf/" + testFileRoot + "-iso19115-3.che.xml",
                Xml.getString(transformed),
                GENERATE_EXPECTED_FILE);

        for (Element record : records) {
            assertEquals("CHE_MD_Metadata", record.getName());
            TestSupport.isValid((Element) record.clone());
        }
    }

    @Test
    public void convertSwissBoundariesEch0271Xtf() throws Exception {
        transformToIsoCompareValidate("eCH0271_swissBoundaries3D");
    }

    @Test
    public void convertReleveAvalanchesValaisEch0271Xtf() throws Exception {
        transformToIsoCompareValidate("zoneReleveAvalanchesValais");
    }

    @Test
    public void convertZeckenModellEch0271Xtf() throws Exception {
        transformToIsoCompareValidate("zeckenmodell");
    }

    @Test
    public void convertSpritzasbestkatasterUsterEch0271Xtf() throws Exception {
        transformToIsoCompareValidate("spritzasbestkatasterUster");
    }

    @Test
    public void convertMultilingualMetadataIdentifierEch0271Xtf() throws Exception {
        transformToIsoCompareValidate("eCH0271_multilingual_identifier");
    }

    private static Element transform(String testFileRoot) throws Exception {
        Path xslFile = getResourceInsideSchema("convert/eCH-0271-XTF/fromECH0271-XTF.xsl");
        Path xmlFile = getResource("ech0271-xtf/" + testFileRoot + ".xtf");

        Element source = Xml.loadFile(xmlFile);
        return Xml.transform(source, xslFile);
    }

    private static Element transformToIsoCompareValidate(String testFileRoot) throws Exception {
        Element transformed = transform(testFileRoot);

        assertEquals("Expected CHE_MD_Metadata, got: " + transformed.getName(), "CHE_MD_Metadata", transformed.getName());

        TestSupport.assertGeneratedDataByteMatchExpected(
                "ech0271-xtf/" + testFileRoot + "-iso19115-3.che.xml",
                Xml.getString(transformed),
                GENERATE_EXPECTED_FILE);

        TestSupport.isValid(transformed);
        return transformed;
    }
}