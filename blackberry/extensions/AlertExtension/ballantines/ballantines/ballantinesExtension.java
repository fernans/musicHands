package ballantines;

import org.w3c.dom.Document;

import net.rim.device.api.browser.field2.BrowserField;
import net.rim.device.api.script.ScriptEngine;
import net.rim.device.api.web.WidgetConfig;
import net.rim.device.api.web.WidgetExtension;

public final class ballantinesExtension implements WidgetExtension {

	private ballantinesNamespace localInstance;
	
	public ballantinesExtension() {
		localInstance=new ballantinesNamespace();
	}
	
	public String[] getFeatureList() {
		// TODO Auto-generated method stub
		String[] result = new String[1];
		result[0] = "ballantines.musichands";
		return result;
	}

	public void loadFeature(String feature, String version, Document doc,
			ScriptEngine scriptEngine) throws Exception {
		// TODO Auto-generated method stub
		if (feature == "ballantines.musichands") {
			scriptEngine.addExtension("ballantines.musichands", localInstance);
		}

	}

	public void register(WidgetConfig widgetConfig, BrowserField browserField) {
		// TODO Auto-generated method stub

	}

	public void unloadFeatures(Document doc) {
		// TODO Auto-generated method stub

	}

}
