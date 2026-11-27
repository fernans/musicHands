package  {
	import flash.events.Event;
	import flash.net.URLLoader;
	import flash.net.URLRequest;
	import flash.xml.XMLDocument;
	import flash.xml.XMLNode;
	
	public class Config {
		
		private var xmlLoader:URLLoader;
		
		public var estilos:Array=new Array();
		public var server:String;
		public var mezclaBallantines:String;
		public var mezclaPistas:String;
		public var salida:String;
		public var modoCompleto:Boolean=true;
		
		public function Config() {
			// constructor code
			xmlLoader = new URLLoader();
			xmlLoader.addEventListener(Event.COMPLETE,init);
		}
		
		public function load(url:String="config.xml") {
			xmlLoader.load(new URLRequest("config.xml"));
		}

		private function init(e:Event=null) {
			// PARSER DE XML-CONFIG
			var xml:XMLDocument = new XMLDocument(xmlLoader.data);
			var node:XMLNode = xml.firstChild;
			node=node.firstChild;
			while (node!=null) {
				if (node.localName=="general") {
					trace("general:");
					var general:XMLNode = node.firstChild;
					while (general!=null) {
						if (general.localName=="server") {
							trace("server: "+general);
							server=general.attributes.url;
						}
						if (general.localName=="mezclador") {
							trace("mezclador: "+general);
							mezclaBallantines=general.attributes.ballantines;
							mezclaPistas=general.attributes.pistas;
							salida=general.attributes.salida;
						}
						if (general.localName=="modo") {
							trace("modo: "+general);
							modoCompleto=(general.attributes.completo!="false");
						}
						general=general.nextSibling;
					}
				}
				if (node.localName=="estilos") {
					trace("estilos:");
					var estilo:XMLNode = node.firstChild;
					while (estilo!=null) {
						if (estilo.localName=="estilo") {
							trace("estilo: "+estilo);
							var est:Estilo=new Estilo();
							est.titulo=estilo.attributes.titulo;
							est.sample=estilo.attributes.sample;
							est.base=estilo.attributes.base;
							est.prefijo=estilo.attributes.prefijo;
							estilos.push(est);
						}
						estilo=estilo.nextSibling;
					}
				}
				node=node.nextSibling;
			}
			// fin PARSER DE XML-CONFIG
		}

	}
	
}
