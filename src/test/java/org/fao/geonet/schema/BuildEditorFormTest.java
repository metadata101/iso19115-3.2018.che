/*
 * Copyright (C) 2001-2025 Food and Agriculture Organization of the
 * United Nations (FAO-UN), United Nations World Food Programme (WFP)
 * and United Nations Environment Programme (UNEP)
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or (at
 * your option) any later version.
 *
 * This program is distributed in the hope that it will be useful, but
 * WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU
 * General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the Free Software
 * Foundation, Inc., 51 Franklin St, Fifth Floor, Boston, MA 02110-1301, USA
 *
 * Contact: Jeroen Ticheler - FAO - Viale delle Terme di Caracalla 2,
 * Rome - Italy. email: geonetwork@osgeo.org
 */

package org.fao.geonet.schema;

import org.fao.geonet.utils.ResolverWrapper;
import org.fao.geonet.utils.TransformerFactoryFactory;
import org.fao.geonet.utils.Xml;
import org.jdom.Element;
import org.jdom.output.Format;
import org.jdom.output.XMLOutputter;
import org.junit.AfterClass;
import org.junit.Before;
import org.junit.BeforeClass;
import org.junit.Test;

import java.lang.reflect.Field;
import java.net.URISyntaxException;
import java.nio.file.Path;
import java.util.Map;

import org.jdom.Namespace;

import static org.fao.geonet.schema.TestSupport.getResource;

public class BuildEditorFormTest {

	private static final boolean GENERATE_EXPECTED_FILE = false;

	private static Field resolverMapField;

	@Before
	public void initSaxon() {
		TransformerFactoryFactory.init("net.sf.saxon.TransformerFactoryImpl");
	}

	@BeforeClass
	public static void initOasis() throws NoSuchFieldException, IllegalAccessException, URISyntaxException {
		resolverMapField = ResolverWrapper.class.getDeclaredField("resolverMap");
		resolverMapField.setAccessible(true);
		((Map<?, ?>) resolverMapField.get(null)).clear();

		String catFiles = getResource("gn-site/WEB-INF/oasis-catalog.xml") + ";" + addRequiredSchemasAndDisableConflictingOne();
		System.setProperty("jeeves.xml.catalog.files", catFiles);
		ResolverWrapper.createResolverForSchema("DEFAULT", null);
		ResolverWrapper.getInstance().setBlankXSLFile(getResource("config/blank.xsl").toAbsolutePath().toString());
	}

	@AfterClass
	public static void clearOasis() throws IllegalAccessException {
		((Map<?,?>) resolverMapField.get(null)).clear();
	}

	@Test
	public void amphibiansEdit() throws Exception {
		Path xslFile = getResource("gn-site/xslt/ui-metadata/edit/edit.xsl");
		Path xmlFile = getResource("amphibians-19115-3.che-raw-french-inflated-for-edition.xml");
		Element inflatedMd = Xml.loadFile(xmlFile);

		Element editorForm = Xml.transform(inflatedMd, xslFile);

		XMLOutputter xmlOutputter = new XMLOutputter(Format.getPrettyFormat().setLineSeparator("\n"));
		String actual = xmlOutputter.outputString(editorForm);

		TestSupport.assertGeneratedDataByteMatchExpected("amphibians-19115-3.che-editor-form.xml", actual, GENERATE_EXPECTED_FILE);
	}

	@Test
	public void editFullViewIdentificationInfoTab() throws Exception {
		Path xslFile = getResource("gn-site/xslt/ui-metadata/edit/edit.xsl");
		Path xmlFile = getResource("asiatischeHornisse-19115-3.che-raw-french-inflated-for-edition.xml");
		Element inflatedMd = Xml.loadFile(xmlFile);

		Element editorForm = Xml.transform(inflatedMd, xslFile);

		XMLOutputter xmlOutputter = new XMLOutputter(Format.getPrettyFormat().setLineSeparator("\n"));
		String actual = xmlOutputter.outputString(editorForm);

		TestSupport.assertGeneratedDataByteMatchExpected("asiatischeHornisse-19115-3.che-editor-form.xml", actual, GENERATE_EXPECTED_FILE);
	}

	@Test
	public void secretariatIbatEdit() throws Exception {
		Path xslFile = getResource("gn-site/xslt/ui-metadata/edit/edit.xsl");
		Path xmlFile = getResource("subtemplates/secretariat-ibat-19115-3.che-raw-inflated-for-edition.xml");
		Element inflatedMd = Xml.loadFile(xmlFile);

		Element editorForm = Xml.transform(inflatedMd, xslFile);
		XMLOutputter xmlOutputter = new XMLOutputter(Format.getPrettyFormat().setLineSeparator("\n"));
		String actual = xmlOutputter.outputString(editorForm);

		TestSupport.assertGeneratedDataByteMatchExpected("subtemplates/secretariat-ibat-19115-3.che-editor-form.xml", actual, GENERATE_EXPECTED_FILE);
	}

	@Test
	public void secretariatIbatEditForTemplateOfSubTemplate() throws Exception {
		Path xslFile = getResource("gn-site/xslt/ui-metadata/edit/edit.xsl");
		Path xmlFile = getResource("subtemplates/secretariat-ibat-19115-3.che-raw-inflated-for-edition.xml");
		Element inflatedMd = Xml.loadFile(xmlFile);

		Xml.selectElement(inflatedMd, "*//isTemplate").setText("t");
		Element editorForm = Xml.transform(inflatedMd, xslFile);
		XMLOutputter xmlOutputter = new XMLOutputter(Format.getPrettyFormat().setLineSeparator("\n"));
		String actual = xmlOutputter.outputString(editorForm);
		actual = actual.replace(" value=\"t\"", " value=\"s\"");

		TestSupport.assertGeneratedDataByteMatchExpected("subtemplates/secretariat-ibat-19115-3.che-editor-form.xml", actual, GENERATE_EXPECTED_FILE);
	}

	@Test
	public void amphibiansRelations() throws Exception {
		Path xslFile = getResource("gn-site/xslt/services/metadata/relation.xsl");
		Path xmlFile = getResource("amphibians-19115-3.che-raw-french-inflated-for-getRelatedResources.xml");
		Element inflatedMd = Xml.loadFile(xmlFile);

		Element related = Xml.transform(inflatedMd, xslFile);

		XMLOutputter xmlOutputter = new XMLOutputter(Format.getPrettyFormat().setLineSeparator("\n"));
		String actual = xmlOutputter.outputString(related);

		TestSupport.assertGeneratedDataByteMatchExpected("amphibians-19115-3.che-related.xml", actual, GENERATE_EXPECTED_FILE);
	}

	@Test
	public void rawZonesDeTranquilliteEdit() throws Exception {
		Path xslFile = getResource("gn-site/xslt/ui-metadata/edit/edit.xsl");
		Path xmlFile = getResource("raw-zonesDeTranquillite-19115-3.che-raw-french-inflated-for-edition.xml");
		Element inflatedMd = Xml.loadFile(xmlFile);

		Element editorForm = Xml.transform(inflatedMd, xslFile);

		XMLOutputter xmlOutputter = new XMLOutputter(Format.getPrettyFormat().setLineSeparator("\n"));
		String actual = xmlOutputter.outputString(editorForm);

		TestSupport.assertGeneratedDataByteMatchExpected("raw-zonesDeTranquillite-19115-3.che-editor-form.xml", actual, GENERATE_EXPECTED_FILE);
	}

	private static Path addRequiredSchemasAndDisableConflictingOne() throws URISyntaxException {
		return getResource("config/schemaplugin-uri-catalog.xml");
	}
}