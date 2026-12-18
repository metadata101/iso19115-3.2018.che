package org.fao.geonet.schema;

import java.nio.file.Path;
import java.util.List;
import java.util.Set;
import java.util.TreeSet;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import org.fao.geonet.utils.TransformerFactoryFactory;
import org.fao.geonet.utils.Xml;
import org.jdom.Element;

import static org.fao.geonet.schema.TestSupport.getResource;
import static org.fao.geonet.schema.TestSupport.getResourceInsideSchema;
import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertThrows;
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

    /**
     * Also covers locale countries (ISO 3166-1 alpha-3, CHE and LIE) becoming lan:CountryCode codelist
     * values (alpha-2, CH and LI), as lan:country does not accept a gco:CharacterString.
     */
    @Test
    public void convertSimpleTestEch0271Xtf() throws Exception {
        transformToIsoCompareValidate("eCH0271_simple_test");
    }

    /**
     * The simple test with empty or blank texts, which the XTF schema accepts: the optional ISO
     * elements (organisation name and acronym, delivery point, blank postal code, city, email,
     * extent description, online resource name and description) are left out, the mandatory ones
     * (metadata identifier code, title, abstract, phone number, reference system code, online
     * resource linkage) get gco:nilReason="missing". Without an
     * identifier code there is no metadata link: GeoNetwork assigns the uuid on import. A localised value with an empty Text is
     * empty: its language code is not output as its text. An empty translation (fr in the lineage
     * statement) is dropped, so it needs no locale and adds no PT_FreeText.
     */
    @Test
    public void convertEmptyValuesEch0271Xtf() throws Exception {
        transformToIsoCompareValidate("eCH0271_empty_values");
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

    /**
     * Two records with different default languages (eCH0271_service_operated_dataset with
     * the dataset record in French, other locale German, and its title and abstract in both):
     * each record fills gco:CharacterString with its own default language, not with the
     * language of the first record of the file.
     */
    @Test
    public void convertRecordsWithDifferentDefaultLanguagesEch0271Xtf() throws Exception {
        Element transformed = transform("eCH0271_two_record_languages");

        assertEquals("Expected root wrapper, got: " + transformed.getName(), "root", transformed.getName());
        @SuppressWarnings("unchecked")
        List<Element> records = transformed.getChildren();
        assertEquals(2, records.size());

        String service = Xml.getString(records.get(0));
        assertTrue("service record keeps its German default language",
                service.contains("srv/ger/catalog.search#/metadata/ee4b372c-d4a6-415f-bd09-427542152932"));

        String dataset = Xml.getString(records.get(1));
        assertTrue("dataset linkage in French expected",
                dataset.contains("srv/fre/catalog.search#/metadata/3b7c1d52-8f0e-4a6b-9c21-5d4e7f8a9b10"));
        assertTrue("dataset title in French (its default language) expected",
                dataset.contains("<gco:CharacterString>Carte nationale 1:25 000</gco:CharacterString>"));
        assertTrue("dataset abstract in French (its default language) expected",
                dataset.contains("<gco:CharacterString>Carte nationale 1:25 000 en données raster</gco:CharacterString>"));
        assertFalse("German text must only be a translation in the dataset record",
                dataset.contains("<gco:CharacterString>Landeskarte 1:25 000"));

        for (Element record : records) {
            TestSupport.isValid((Element) record.clone());
        }
    }

    /**
     * Record without default locale, every language of its texts declared as an other locale
     * (conventionDesAlpesTousLesChamps with its German default locale given as an other locale
     * instead): defaultLocale is not required, so the conversion passes without guessing a
     * default language: no mdb:defaultLocale and no metadata linkage (update-fixed-info
     * creates the permalink).
     */
    @Test
    public void convertNoDefaultLocaleEch0271Xtf() throws Exception {
        Element transformed = transform("eCH0271_no_default_locale_valid");
        assertEquals("Expected CHE_MD_Metadata, got: " + transformed.getName(), "CHE_MD_Metadata", transformed.getName());
        String actual = Xml.getString(transformed);

        assertFalse("no default locale must be guessed", actual.contains("<mdb:defaultLocale>"));
        assertFalse("no metadata linkage without default language", actual.contains("<mdb:metadataLinkage>"));
        assertEquals("the XTF locales, and only them, are declared",
                "[DE, EN, FR, IT, RM]", declaredLocales(actual).toString());
        assertEquals("every language used by a translation is declared",
                matches(actual, "locale=\"#([A-Z]+)\""), declaredLocales(actual));
        TestSupport.isValid(transformed);
    }

    /**
     * eCH-0271 row 446: conventionDesAlpesTousLesChamps without its German default locale, whose
     * German texts then use an undeclared language: the conversion fails rather than declaring it.
     */
    @Test
    public void failNoDefaultLocaleUndeclaredLanguageEch0271Xtf() {
        assertThrows(Exception.class, () -> transform("eCH0271_no_default_locale"));
    }

    /**
     * eCH-0271 row 446: a record without any locale (conventionDesAlpesTousLesChamps without
     * default and other locales) whose texts all use undeclared languages: the conversion fails.
     */
    @Test
    public void failNoLocaleEch0271Xtf() {
        assertThrows(Exception.class, () -> transform("eCH0271_no_locale"));
    }

    /**
     * eCH-0271 row 446: each localised text language must be a declared locale
     * (drones_vd before German and English were declared as other locales): the
     * conversion fails rather than declaring them itself.
     */
    @Test
    public void failUndeclaredLanguageEch0271Xtf() {
        assertThrows(Exception.class, () -> transform("eCH0271_undeclared_language"));
    }

    /**
     * eCH-0271 allows several countries per legislation (V1.1.0, Tableau 10), the CHE schema only one:
     * the conversion fails rather than dropping countries.
     */
    @Test
    public void failLegislationWithSeveralCountriesEch0271Xtf() {
        assertThrows(Exception.class, () -> transform("eCH0271_legislation_countries"));
    }

    private static Set<String> declaredLocales(String xml) {
        return matches(xml, "<lan:PT_Locale id=\"([A-Z]+)\"");
    }

    private static Set<String> matches(String text, String regex) {
        Set<String> values = new TreeSet<>();
        Matcher matcher = Pattern.compile(regex).matcher(text);
        while (matcher.find()) {
            values.add(matcher.group(1));
        }
        return values;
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