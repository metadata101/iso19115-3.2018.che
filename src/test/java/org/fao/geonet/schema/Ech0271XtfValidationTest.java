package org.fao.geonet.schema;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;
import java.util.stream.Stream;

import javax.xml.XMLConstants;
import javax.xml.transform.Source;
import javax.xml.transform.stream.StreamSource;
import javax.xml.validation.Schema;
import javax.xml.validation.SchemaFactory;
import javax.xml.validation.Validator;

import org.junit.BeforeClass;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.junit.runners.Parameterized;
import org.junit.runners.Parameterized.Parameters;
import org.xml.sax.ErrorHandler;
import org.xml.sax.SAXParseException;

import static org.fao.geonet.schema.TestSupport.getResource;
import static org.fao.geonet.schema.TestSupport.getResourceInsideSchema;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

/**
 * Validates the eCH-0271 XTF test files against the eCH-0271 INTERLIS XSDs
 * bundled in the plugin (eCH-0271-INTERLIS/), so that the inputs of the
 * XTF → ISO 19115-3 CHE conversion tests are known to be valid XTF.
 */
@RunWith(Parameterized.class)
public class Ech0271XtfValidationTest {

    private static final String XTF_DIR = "ech0271-xtf";
    private static final String REVERSE_SUFFIX = "-reverse-to-ech0271.xtf";

    /**
     * The XSDs do not import each other (ili2c style): they must be loaded
     * together, geometry.xsd before interlis.xsd, which uses its
     * customLineSegment substitution group head.
     */
    private static final String[] XSD_FILES = {
        "geometry.xsd",
        "interlis.xsd",
        "Units.xsd",
        "InternationalCodes_V2.xsd",
        "Localisation_V2.xsd",
        "LocalisationCH_V2.xsd",
        "Dictionaries_V2.xsd",
        "DictionariesCH_V2.xsd",
        "eCH0271.xsd"
    };

    private static Schema schema;

    private final Path xtfFile;

    public Ech0271XtfValidationTest(String fileName, Path xtfFile) {
        this.xtfFile = xtfFile;
    }

    @Parameters(name = "{0}")
    public static List<Object[]> xtfFiles() throws Exception {
        try (Stream<Path> files = Files.list(getResource(XTF_DIR))) {
            List<Object[]> parameters = files
                .filter(file -> file.getFileName().toString().endsWith(".xtf"))
                .filter(file -> !file.getFileName().toString().endsWith(REVERSE_SUFFIX))
                .sorted()
                .map(file -> new Object[]{file.getFileName().toString(), file})
                .collect(Collectors.toList());
            assertFalse("No XTF file found in " + XTF_DIR, parameters.isEmpty());
            return parameters;
        }
    }

    @BeforeClass
    public static void loadSchema() throws Exception {
        Source[] sources = new Source[XSD_FILES.length];
        for (int i = 0; i < XSD_FILES.length; i++) {
            Path xsd = getResourceInsideSchema("eCH-0271-INTERLIS/" + XSD_FILES[i]);
            sources[i] = new StreamSource(xsd.toFile());
        }
        schema = SchemaFactory.newInstance(XMLConstants.W3C_XML_SCHEMA_NS_URI).newSchema(sources);
    }

    @Test
    public void xtfIsValid() throws Exception {
        List<String> errors = validate(xtfFile);
        assertTrue(xtfFile.getFileName() + " is not valid eCH-0271 XTF:\n" + String.join("\n", errors),
            errors.isEmpty());
    }

    /**
     * All validation errors of the file (not only the first one), with their line number.
     */
    private static List<String> validate(Path file) throws Exception {
        List<String> errors = new ArrayList<>();
        Validator validator = schema.newValidator();
        validator.setErrorHandler(new ErrorHandler() {
            @Override
            public void warning(SAXParseException e) {
            }

            @Override
            public void error(SAXParseException e) {
                errors.add("line " + e.getLineNumber() + ": " + e.getMessage());
            }

            @Override
            public void fatalError(SAXParseException e) throws SAXParseException {
                throw e;
            }
        });
        try {
            validator.validate(new StreamSource(file.toFile()));
        } catch (SAXParseException e) {
            errors.add("line " + e.getLineNumber() + ": " + e.getMessage());
        } catch (IOException e) {
            throw new IOException("Cannot read " + file, e);
        }
        return errors;
    }
}