package  {
	
	import flash.display.MovieClip;
	import flash.display.Stage;
	import flash.display.StageDisplayState;
	import flash.system.System;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.events.KeyboardEvent;
	import flash.ui.Keyboard;
	import flash.media.Camera;
	import flash.media.Video;
	import flash.utils.Timer;
	import flash.events.TimerEvent;
	import flash.display.Bitmap;
	import flash.display.BitmapData;
	import flash.geom.Matrix;
	import flash.geom.Rectangle;
	import flash.events.KeyboardEvent;
	import com.greensock.TweenNano;
	import flash.text.TextField;
	import flash.media.Sound;
	import flash.media.SoundChannel;
	import flash.media.Microphone;
	import flash.events.SampleDataEvent;
	import flash.events.ProgressEvent;
	import nochump.util.zip.*;
	import flash.net.URLLoader;
	import flash.net.URLRequest;
	import flash.net.URLVariables;
	import flash.net.URLRequestMethod;
	import flash.net.navigateToURL;
	import flash.utils.ByteArray;
	import flash.utils.Endian;
	import flash.events.IOErrorEvent;
	import flash.events.SecurityErrorEvent;
	import flash.net.NetStream;
	import flash.net.NetConnection;
	import flash.events.NetStatusEvent;
	
	public class main extends MovieClip {
		
		//public const PREFIJO="B_";
			
		public const STEREO=false;	// para los demas = stereo=true
		public const ROTATED=true;	// meter la mano por la izquierda (dedos a la derecha)
		
		private const RUIDO=0.01;		// puerta de ruido (-1 .. 0 .. 1)
		private const LIMITESAMPLE=5;	// en segundos (limite para samples)
		private const LIMITEPISTA=30;	// en segundos (limite para pista)
		
		public const ESTADO_EDAD=-1;
		public const ESTADO_ESPERA=1;
		public const ESTADO_VIDEO=-1;
		public const ESTADO_QUEHACER=-1;
		public const ESTADO_SELECTESTILO=2;
		public const ESTADO_AYUDA=3;
		public const ESTADO_GRABAAUDIO=-1;
		public const ESTADO_CAPTURAMANO=4;
		public const ESTADO_GENERAMUSICA=5;
		public const ESTADO_ESCUCHARMUSICA=6;
		public const ESTADO_GRABAPISTA=-1;
	    public const ESTADO_MAIL=-1;
		public const ESTADO_GENERABALLANTIMES=-1;
		public const ESTADO_ESCUCHARBALLANTIMES=-1;
		public const ESTADO_FIN=7;
		
		
		public var config:Config = new Config();
		
		private var estado:Number=0;
		
		private var foto:Bitmap;	// canvas para imagen analizada
		private var overlay:MovieClip=new MovieClip();	// canvas para añadir lineas de analisis
		private var fotoOrig:Bitmap; // canvas para imagen original (copia)
		
		private var sEstiloPreview:SoundChannel=null;
		private var sonido:Sound=null;
		private var estiloMusica:Number=0;
		private var analizador:Analizador=new Analizador();
		private var procesando:Boolean=false;
		
		private var ns:NetStream;
		
		private var input:Microphone;
		private var grabar:Boolean=false;
		private var silence:Boolean=true;
		private var pistaMicro:Pista=new Pista();
		private var grabarLimite:Number; 	
		
		private var direccion:String;
		private var nombre:String;
		
		private var urlFinal:String;
		private var codigoFinal:String;
		

		
		public function main() {
			stop();
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE, init);
			//this.loaderInfo.addEventListener(Event.COMPLETE, compruebaCargado);
			config.load();
			
		}
		
		public function init(e:Event=null) {
			removeEventListener(Event.ADDED_TO_STAGE, init);
			pistaMicro.reset();
			if (CONFIG::STAND) {
				stage.displayState=StageDisplayState.FULL_SCREEN_INTERACTIVE;
				stage.showDefaultContextMenu=false;
				//stage.addEventListener(KeyboardEvent.KEY_DOWN, tecla);
			}
			//stage.addEventListener(KeyboardEvent.KEY_UP, teclaUp);
			//this.addEventListener(Event.CLOSING, appClosing, false, 0, true);
			// iniciar aplicacion

			cambioEstado(ESTADO_ESPERA);
			//TweenNano.delayedCall(0.00001,cambioEstado,[ESTADO_ESPERA]);

		}
		
		public function appClosing(e:Event) {
			e.preventDefault();
		}
		
		/*
		public function compruebaCargado(e:Event=null) {
			if (this.loaderInfo.bytesLoaded==this.loaderInfo.bytesTotal) {
				bCargando.visible=false;
				bContinuar.visible=true; // podemos seguir
			} else {
				bCargando.visible=true;
				bContinuar.visible=false; // esperar a la carga final
			}
		}
		//*/
		
		/*
		public function activarMicrofono() {
			// micro
			input=Microphone.getMicrophone();
			input.rate=44;
			input.setLoopBack(false);
			input.setSilenceLevel(0);
			input.addEventListener(SampleDataEvent.SAMPLE_DATA, fInput);
		}
		
		public function desactivarMicrofono() {
			input.removeEventListener(SampleDataEvent.SAMPLE_DATA, fInput);
			input=null;
		}
		//*/
		
		public function cambioEstado(nuevoEstado:Number) {
			trace("cambioEstado: "+estado+" >>> "+nuevoEstado);
			// salir de estado anterior
			switch (estado) {
				case ESTADO_EDAD:
					bContinuar.removeEventListener(MouseEvent.CLICK, compruebaEdad);
					txtAlerta.visible=false;
					break;
				case ESTADO_ESPERA:
					bContinuar.removeEventListener(MouseEvent.CLICK, avanzaEstado );
					break;
				case ESTADO_VIDEO:
					bContinuar.removeEventListener(MouseEvent.CLICK, avanzaEstado );
					video.attachNetStream(null);
					if (ns!=null) ns.close();
					break;
				case ESTADO_QUEHACER:
					/*
					bMano.removeEventListener(MouseEvent.CLICK, avanzaEstado);
					bBallantines.removeEventListener(MouseEvent.CLICK, avanzaABallantines);
					//*/
					break;
				case ESTADO_AYUDA:
					bContinuar.addEventListener(MouseEvent.CLICK, avanzaEstado);
					break;
				case ESTADO_GRABAAUDIO:
					/*
					desactivarMicrofono();
					grabar=false;
					if (sEstiloPreview!=null) sEstiloPreview.stop();
					bContinuar.removeEventListener(MouseEvent.CLICK, avanzaEstado );
					bRec.removeEventListener(MouseEvent.CLICK, recSample);
					bPlay.removeEventListener(MouseEvent.CLICK, playSample);
					bStop.removeEventListener(MouseEvent.CLICK, stopSample);
					pistaMicro.removeEventListener(ProgressEvent.PROGRESS, updateBarraSample);
					//*/
					break;
				case ESTADO_SELECTESTILO:
					if (sEstiloPreview!=null) sEstiloPreview.stop();
					bContinuar.removeEventListener(MouseEvent.CLICK, avanzaSegunEstilo );
					bEstilo1.removeEventListener(MouseEvent.CLICK, seleccionarEstilo);
					bEstilo2.removeEventListener(MouseEvent.CLICK, seleccionarEstilo);
					bEstilo3.removeEventListener(MouseEvent.CLICK, seleccionarEstilo);
					bEstilo4.removeEventListener(MouseEvent.CLICK, seleccionarEstilo);
					bEstilo5.removeEventListener(MouseEvent.CLICK, seleccionarEstilo);
					//bEstilo6.removeEventListener(MouseEvent.CLICK, seleccionarEstilo);
					break;
				case ESTADO_CAPTURAMANO:
					bCaptura.removeEventListener(MouseEvent.CLICK, procesarImagen );
					bRepetir.removeEventListener(MouseEvent.CLICK, vaciarImagen );
					bContinuar.removeEventListener(MouseEvent.CLICK, avanzaEstado );
					videoCamara.attachCamera(null);
					break;
				case ESTADO_GENERAMUSICA:
					//bAtras.removeEventListener(MouseEvent.CLICK, retrocedeEstado );
					//bContinuar.removeEventListener(MouseEvent.CLICK, avanzaAfin);
					break;
				case ESTADO_ESCUCHARMUSICA:
					if (sEstiloPreview!=null) sEstiloPreview.stop();
					bPlay.removeEventListener(MouseEvent.CLICK, escucharResultado);
					bContinuar.removeEventListener(MouseEvent.CLICK, avanzaAfin);
					break;
				case ESTADO_GRABAPISTA:
					/*
					stopSample();
					detenerPista();
					desactivarMicrofono();
					grabar=false;
					if (sEstiloPreview!=null) sEstiloPreview.stop();
					bContinuar.removeEventListener(MouseEvent.CLICK, avanzaEstado );
					//bAtras.removeEventListener(MouseEvent.CLICK, function(e:Event=null){cambioEstado(ESTADO_SELECTESTILO);} );
					bRec.removeEventListener(MouseEvent.CLICK, recSample);
					bRec.removeEventListener(MouseEvent.CLICK, empezarGrabarPista);
					bPlay.removeEventListener(MouseEvent.CLICK, playSample);
					bStop.removeEventListener(MouseEvent.CLICK, stopSample);
					bStop.removeEventListener(MouseEvent.CLICK, detenerPista);
					pistaMicro.removeEventListener(ProgressEvent.PROGRESS, updateBarraSample);
					//*/
					break;
				case ESTADO_GENERABALLANTIMES:
					//bContinuar.removeEventListener(MouseEvent.CLICK, avanzaEstado);
					//bContinuar.removeEventListener(MouseEvent.CLICK, avanzaAfin);
					//bAtras.removeEventListener(MouseEvent.CLICK, retrocedeEstado );
					break;
				case ESTADO_ESCUCHARBALLANTIMES:
					/*
					if (sEstiloPreview!=null) sEstiloPreview.stop();
					bPlay.removeEventListener(MouseEvent.CLICK, escucharResultado);
					bContinuar.removeEventListener(MouseEvent.CLICK, avanzaAfin);
					//*/
					break;
				case ESTADO_MAIL:
					//bContinuar.removeEventListener(MouseEvent.CLICK, compruebaEmail );
					//bAtras.removeEventListener(MouseEvent.CLICK, reset );
					break;
				case ESTADO_FIN:
					if (sEstiloPreview!=null) sEstiloPreview.stop();
					bContinuar.removeEventListener(MouseEvent.CLICK, reset);
					break;
				default:
				break;
			}
			trace("---");
			// cambiar estado actual
			estado=nuevoEstado;
			gotoAndStop(estado);
			// entrar en estado nuevo
			switch(estado) {
				case ESTADO_EDAD:
					bContinuar.addEventListener(MouseEvent.CLICK, compruebaEdad);
					txtDia.text=""; txtMes.text=""; txtAno.text="";
					//stage.focus=txtDia;
					txtAlerta.visible=false;
					break;
				case ESTADO_ESPERA:
					bContinuar.addEventListener(MouseEvent.CLICK, avanzaEstado );
					//compruebaCargado();
					break;
				case ESTADO_VIDEO:
					bContinuar.addEventListener(MouseEvent.CLICK, avanzaEstado );
					var nc:NetConnection = new NetConnection();
						nc.connect(null);
						ns = new NetStream(nc);
						ns.play("videoCarlosJean.flv");
						ns.client={};
						ns.client.onMetaData=function(it:Object):void {};
						ns.client.onCuePoint=function(it:Object):void {};
						video.attachNetStream(ns);
					/*
					if (!config.modoCompleto) { 
						cambioEstado(this.ESTADO_SELECTESTILO);
					} else {
						bContinuar.addEventListener(MouseEvent.CLICK, avanzaEstado );
						var nc:NetConnection = new NetConnection();
						nc.connect(null);
						ns = new NetStream(nc);
						ns.play("videoCarlosJean.flv");
						video.attachNetStream(ns);
					}
					//*/
					break;
				case ESTADO_QUEHACER:
					/*
					bMano.addEventListener(MouseEvent.CLICK, avanzaEstado);
					bBallantines.addEventListener(MouseEvent.CLICK, avanzaABallantines);
					if (CONFIG::WEB) cambioEstado(this.ESTADO_SELECTESTILO);
					//*/
					break;
				case ESTADO_AYUDA:
					bContinuar.addEventListener(MouseEvent.CLICK, avanzaEstado);
					break;
				case ESTADO_GRABAAUDIO:
					/*
					activarMicrofono();
					bContinuar.addEventListener(MouseEvent.CLICK, avanzaEstado );
					bContinuar.visible=false;
					barraProgreso.scaleX=0;barraProgresoFin.scaleX=0;
					grabarLimite=LIMITESAMPLE;
					bRec.addEventListener(MouseEvent.CLICK, recSample);
					bPlay.addEventListener(MouseEvent.CLICK, playSample);
					bStop.addEventListener(MouseEvent.CLICK, stopSample);
					pistaMicro.addEventListener(ProgressEvent.PROGRESS, updateBarraSample);
					//*/
					break;
				case ESTADO_SELECTESTILO:
					estiloMusica=0; // obligar a marcar denuevo un estilo
					bContinuar.addEventListener(MouseEvent.CLICK, avanzaSegunEstilo );
					bContinuar.visible=false;
					bEstilo1.addEventListener(MouseEvent.CLICK, seleccionarEstilo);
					bEstilo2.addEventListener(MouseEvent.CLICK, seleccionarEstilo);
					bEstilo3.addEventListener(MouseEvent.CLICK, seleccionarEstilo);
					bEstilo4.addEventListener(MouseEvent.CLICK, seleccionarEstilo);
					bEstilo5.addEventListener(MouseEvent.CLICK, seleccionarEstilo);
					//bEstilo6.addEventListener(MouseEvent.CLICK, seleccionarEstilo);
					bEstilo1.txt.text=(config.estilos[0] as Estilo).titulo;
					bEstilo2.txt.text=(config.estilos[1] as Estilo).titulo;
					bEstilo3.txt.text=(config.estilos[2] as Estilo).titulo;
					bEstilo4.txt.text=(config.estilos[3] as Estilo).titulo;
					bEstilo5.txt.text=(config.estilos[4] as Estilo).titulo;
					//bEstilo6.txt.text=(config.estilos[5] as Estilo).titulo;
					break;
				case ESTADO_CAPTURAMANO:
					vaciarImagen();						
					procesando=false;
					var cam:Camera=Camera.getCamera();
					cam.setMode(640,480,24,true);
					videoCamara.attachCamera(cam);
					//videoCamara.scaleX=-100;
					//videoCamara.x+=videoCamara.width;
					//var mirror:Matrix=new Matrix(); mirror.scale(-1,1);
					//videoCamara.transform.matrix=mirror;
					videoCamara.scaleY*=-1;
					videoCamara.x+=videoCamara.width;
					bContinuar.addEventListener(MouseEvent.CLICK, avanzaEstado );
					bContinuar.visible=false;
					bCaptura.addEventListener(MouseEvent.CLICK, capturarImagen );
					bRepetir.addEventListener(MouseEvent.CLICK, vaciarImagen );
					bRepetir.visible=false;
					break;
				case ESTADO_GENERAMUSICA:
					txtAlerta.visible=false;
					fotoOrigOutput.visible=false;
					//bAtras.addEventListener(MouseEvent.CLICK, retrocedeEstado );
					//bContinuar.addEventListener(MouseEvent.CLICK, avanzaAfin);
					enviarPiezas();
					break;
				case ESTADO_ESCUCHARMUSICA:
					videoDecoracion.gotoAndStop(1);
					fotoOrigOutput.visible=true;
					//fotoOrigOutput.addChild(fotoOrig);
					bPlay.addEventListener(MouseEvent.CLICK, escucharResultado);
					bContinuar.addEventListener(MouseEvent.CLICK, avanzaAfin);
					bContinuar.visible=false;
					break;
				case ESTADO_GRABAPISTA:
					/*
					activarMicrofono();
					bContinuar.addEventListener(MouseEvent.CLICK, avanzaEstado );
					bContinuar.visible=false;
					//bAtras.addEventListener(MouseEvent.CLICK, function(e:Event=null){cambioEstado(ESTADO_SELECTESTILO);} );
					barraProgreso.scaleX=0;barraProgresoFin.scaleX=0;
					grabarLimite=LIMITEPISTA;
					pistaMicro.reset();
					bRec.addEventListener(MouseEvent.CLICK, recSample);
					bRec.addEventListener(MouseEvent.CLICK, empezarGrabarPista);
					bPlay.addEventListener(MouseEvent.CLICK, playPista);
					bStop.addEventListener(MouseEvent.CLICK, stopSample);
					bStop.addEventListener(MouseEvent.CLICK, detenerPista);
					pistaMicro.addEventListener(ProgressEvent.PROGRESS, updateBarraSample);
					//*/
					break;
				case ESTADO_GENERABALLANTIMES:
					/*
					txtAlertaNoDect.visible=false;
					//bContinuar.addEventListener(MouseEvent.CLICK, avanzaEstado);
					//bContinuar.addEventListener(MouseEvent.CLICK, avanzaAfin);
					//bAtras.addEventListener(MouseEvent.CLICK, retrocedeEstado );
					enviarPiezas();
					//*/
					break;
				case ESTADO_ESCUCHARBALLANTIMES:
					/*
					videoDecoracion.gotoAndStop(1);
					bPlay.addEventListener(MouseEvent.CLICK, escucharResultado);
					bContinuar.addEventListener(MouseEvent.CLICK, avanzaAfin);
					bContinuar.visible=false;
					//*/
					break;
				case ESTADO_MAIL:
					/*
					bContinuar.addEventListener(MouseEvent.CLICK, compruebaEmail );
					txtAlertaEmail.visible=false;
					txtAlertaNombre.visible=false;
					txtEmail.text="";
					txtNombre.text="";
					stage.focus = txtNombre;
					txtNombre.addEventListener(KeyboardEvent.KEY_DOWN, tecla);
					txtEmail.addEventListener(KeyboardEvent.KEY_DOWN, tecla);
					if (txtEmail2.visible) txtEmail2.addEventListener(KeyboardEvent.KEY_DOWN, tecla);
					txtNombre.addEventListener(KeyboardEvent.KEY_UP, teclaUp);
					txtEmail.addEventListener(KeyboardEvent.KEY_UP, teclaUp);
					//*/
					break;
				case ESTADO_FIN:
					// mostrar codigo con enlace
					if (codigoFinal.length>0 && codigoFinal.indexOf("-")==-1) {
						// en la web, hacer el codigo enlace al mp3
						//tCodigo.htmlText="<a href='"+config.server+"codigo.php?codigo="+codigoFinal+"'>"+codigoFinal+"</a>";
						//tCodigo.addEventListener(MouseEvent.CLICK, saltarAweb);
						tCodigo.text=codigoFinal;
						bInvisible.addEventListener(MouseEvent.CLICK, saltarAweb);
					}
					bContinuar.addEventListener(MouseEvent.CLICK, reset);
					break;
				default:
				break;
			}
		}
		
		public function avanzaEstado(e:Event=null) {
			cambioEstado(estado+1);
		}
		
		public function retrocedeEstado(e:Event=null) {
			cambioEstado(estado-1);
		}
		
		public function reset(e:Event=null) {
			cambioEstado(ESTADO_ESPERA);
		}
		
		public function avanzaAfin(e:Event=null) {
			cambioEstado(ESTADO_FIN);
			//cambioEstado(ESTADO_ENVIAR);
		}
		
		public function compruebaEdad(e:Event=null) {
			var dia:Number=new Number(txtDia.text);
			var mes:Number=new Number(txtMes.text)-1;
			var ano:Number=new Number(txtAno.text);
			var nacim:Date=new Date(ano,mes,dia);
			var hoy:Date=new Date();
			var edad:Date=new Date();
			edad.setTime(hoy.valueOf()-nacim.valueOf());
			trace("hoy:   "+hoy.toDateString());
			trace("nacim: "+nacim.toDateString());
			trace("edad:  "+edad.toDateString());
			trace("años:  "+(edad.fullYear-1970));
			var valido:Boolean=((edad.fullYear-1970)>=18);
			// override - algun campo vacio
			if (isNaN(dia) || isNaN(mes) || isNaN(ano)) valido=false;
			if (valido) {
				avanzaEstado();
			} else {
				txtAlerta.visible=true;
				TweenNano.delayedCall(3, function(){txtAlerta.visible=false;txtDia.text="";txtMes.text="";txtAno.text="";stage.focus=txtDia;} );
			}
		}
		
		public function seleccionarEstilo(e:Event=null) {
			if (e!=null) {
				// deseleccionar los anteriore
				bEstilo1.gotoAndStop(1);
				bEstilo2.gotoAndStop(1);
				bEstilo3.gotoAndStop(1);
				bEstilo4.gotoAndStop(1);
				bEstilo5.gotoAndStop(1);
				//bEstilo6.gotoAndStop(1);
				var t:MovieClip;
				if (e.target is TextField) t=((e.target as TextField).parent as MovieClip);
			  	else t=e.target as MovieClip;
				// obtener valor del seleccionado
				var sel:String=t.name;
				trace("seleccionando: "+sel+" ("+sel.substr(sel.length-1)+")");
				// seleccionar el nuevo
				estiloMusica=Number(sel.substr(sel.length-1));
				t.gotoAndStop(2);
				
				// hacer sonar la musica
				if (sEstiloPreview!=null) sEstiloPreview.stop();
				trace("sonando: "+(config.estilos[estiloMusica-1] as Estilo).sample);
				sonido=new Sound(new URLRequest((config.estilos[estiloMusica-1] as Estilo).sample));
				sEstiloPreview=sonido.play();
				
				bContinuar.visible=true;
			}
		}
		
		public function avanzaSegunEstilo(e:Event=null) {
			//if (estiloMusica==6) { // estilo ballantimes
			//	cambioEstado(this.ESTADO_GRABAPISTA);
			//} else if (estiloMusica>0) {
				cambioEstado(this.ESTADO_AYUDA);
				//avanzaEstado(null);
			//}
			// else, sin estilo seleccionado, no avanzar
		}
		
		public function avanzaABallantines(e:Event=null) {
			estiloMusica=6;	// forzar Ballantines
			sonido=new Sound(new URLRequest((config.estilos[estiloMusica-1] as Estilo).sample));
			cambioEstado(this.ESTADO_GRABAPISTA);
		}
		
		
		
		
		
		
		
		//
		
		public function capturarImagen(e:Event=null) {
			if (CONFIG::WEB) {
				// en la web, esperar 5 segundos
				if (txtContador.visible==false) { //solo si no estaba ya iniciado
					vaciarImagen();
					txtContador.text="5";
					txtContador.visible=true;
					TweenNano.delayedCall(1,contador);
				}
			} else {
				if (!procesando) { //si ya le he dado... no permitir doble clic
					procesando=true;
					vaciarImagen();
					txtAlertaAnalisis.visible=true;
					TweenNano.delayedCall(0.5,procesarImagen);
				}
			}
		}
		
		public function contador(e:Event=null) {
			if (txtContador.visible) { // si se oculta, se detiene la cuenta
				var n:Number=Number(txtContador.text);
				n--;
				if (n<0) {//fin del tiempo
					txtContador.visible=false;
					procesarImagen();
				} else { //seguir contando
					txtContador.text=n.toString();
					TweenNano.delayedCall(1,contador);
				}
			}
		}
		
		public function procesarImagen(e:Event=null) {
			siluetaMano.visible=false;
			tInfo.visible=false;
			videoOutput.visible=true;
			histograma.visible=false;
			
			var temp:BitmapData;
			var m:Matrix = new Matrix();
			m.scale(-4,4);
			if (videoCamara.rotation>0) {
				m.rotate(-Math.PI*0.5);
				temp=new BitmapData(480,640,false,0x000000);
			} else {
				m.translate(640,0);
				temp=new BitmapData(640,480,false,0x000000);
			}
			temp.draw(videoCamara,m);
			
			// testing
			//temp=new BitmapData(480,640,false,0x000000);
			//temp.draw(new mano_muestra());
			
			// mostrar(copiar) imagen original (antes de mandarla a analizar)
			if (fotoOrig==null) {
				fotoOrig=new Bitmap(temp.clone(),"auto",true);
				fotoOrig.scaleX=fotoOrig.scaleY=1;
			} else fotoOrig.bitmapData=temp.clone();
			if (!this.fotoOrigOutput.contains(fotoOrig)) {
				fotoOrigOutput.addChild(fotoOrig);
			}
				
			// mostrar imagen analizada (y overlay, e histograma)
			if (foto==null) {
				foto = new Bitmap(temp,"auto",true);
				if (!this.videoOutput.contains(foto)) {
					videoOutput.addChild(foto);
					videoOutput.addChild(analizador.overlay);
					histograma.addChild(analizador.histograma);
				}
			} else foto.bitmapData=temp;
			histograma.visible=false;
			
			analizador.tInfo=tInfo;
			// mandar la imagen a analizar (temp se modificará)
			if (analizador.analizarImagen(temp)) {
				txtAlertaOk.visible=true;
				bContinuar.visible=true;
				bCaptura.visible=false;
				/*
				// mano encontrada, mostrar datos
				tInfo.text="Area: "+analizador.rArea.toFixed(2)+"%\n";
				tInfo.appendText("Contorno: "+analizador.rContorno.toFixed(2)+"%\n");
				tInfo.appendText("Ancho Palma:"+analizador.rAnchoPalma.toFixed(2)+"\n");
				tInfo.appendText("\n");
				tInfo.appendText("Dedo 0:\n");
				tInfo.appendText("  largo: "+analizador.rLargo0.toFixed(2)+"\n");
				tInfo.appendText("  ancho: "+analizador.rAncho0.toFixed(2)+"\n");
				tInfo.appendText("Dedo 1:\n");
				tInfo.appendText("  largo: "+analizador.rLargo1.toFixed(2)+"\n");
				tInfo.appendText("  ancho: "+analizador.rAncho1.toFixed(2)+"\n");
				tInfo.appendText("Dedo 2:\n");
				tInfo.appendText("  largo: "+analizador.rLargo2.toFixed(2)+"\n");
				tInfo.appendText("  ancho: "+analizador.rAncho2.toFixed(2)+"\n");
				tInfo.appendText("Dedo 3:\n");
				tInfo.appendText("  largo: "+analizador.rLargo3.toFixed(2)+"\n");
				tInfo.appendText("  ancho: "+analizador.rAncho3.toFixed(2)+"\n");
				tInfo.appendText("Dedo 4:\n");
				tInfo.appendText("  largo: "+analizador.rLargo4.toFixed(2)+"\n");
				tInfo.appendText("  ancho: "+analizador.rAncho4.toFixed(2)+"\n");
				//*/
			} else {
				// mano NO encontrada, ocultar datos
				//tInfo.text="Mano NO encontrada.\nIntentelo de nuevo.";
				txtAlertaNoDect.visible=true;
				bRepetir.visible=true;
			}
			txtAlertaAnalisis.visible=false;
			procesando=false;
			
		}
		
		public function vaciarImagen(e:Event=null) {
			txtContador.visible=false;
			bContinuar.visible=false;
			bRepetir.visible=false;
			txtAlertaOk.visible=false;
			txtAlertaAnalisis.visible=false;
			txtAlertaNoDect.visible=false;
			if (foto!=null && videoOutput!=null && videoOutput.contains(foto)) videoOutput.removeChild(foto);
			foto=null;
			if (analizador.overlay!=null && videoOutput!=null && videoOutput.contains(analizador.overlay)) {videoOutput.removeChild(analizador.overlay);videoOutput.visible=false;}
			if (analizador.histograma!=null && histograma!=null && histograma.contains(analizador.histograma)) {histograma.removeChild(analizador.histograma);histograma.visible=false;}
			if (tInfo!=null) {tInfo.text="";tInfo.visible=false;}
			siluetaMano.visible=true;
		}
	
	
		/*
		public function recSample(e:Event=null) {
			if (!grabar) {// si parado, empezar a grabar
				if (bContinuar!=null) bContinuar.visible=true;
				pistaMicro.reset();barraProgresoFin.scaleX=0;
				grabar=true;
			} else { // si grabando, simplemente parar
				stopSample();
				detenerPista();
			}
			//silence=false;
		}
		
		public function silenceSample(e:Event = null) {
			//silence=true;
		}
		
		public function stopSample(e:Event=null) {
			grabar=false;
			//silence=true;
			pistaMicro.stopPista();
			//pistaMicro.reset();
			//barraProgresoFin.scaleX=0;
		}
		
		public function playSample(e:Event=null) {
			grabar=false;
			//silence=true;
			pistaMicro.playPista();
		}
		
		public function empezarGrabarPista(e:Event=null) {
			// hacer sonar la musica
			if (grabar) {
				if (sEstiloPreview!=null) sEstiloPreview.stop();
				sEstiloPreview=sonido.play();
			}
		}
		
		public function detenerPista(e:Event = null) {
			if (sEstiloPreview!=null) sEstiloPreview.stop();
		}
		
		public function playPista(e:Event=null) {
			if (sEstiloPreview!=null) sEstiloPreview.stop();
			playSample();
			sEstiloPreview=sonido.play();
		}
	
		public function updateBarraSample(e:Event=null) {
			barraProgreso.scaleX=(pistaMicro.getPosicion()/grabarLimite); // maximo 5 segundos
			if (barraProgreso.scaleX>1) {
				barraProgreso.scaleX=1;
			}
		}
	
		// grabar de micro
		public function fInput(e:SampleDataEvent) {
			if (grabar) {
				if (pistaMicro==null) {
					// inicio de nueva grabacion (pista nueva)
					pistaMicro=new Pista();
				}
				if (pistaMicro!=null) {
					// tenemos pista en la que grabar
					var t:Number, at:Number;
					var localStereo:Boolean;
					localStereo=(e.data.bytesAvailable<8192);
					while (e.data.bytesAvailable>0) {
						t=e.data.readFloat();
						//if (silence) t=0;
						// puerta de ruido
						at=Math.abs(t);
						if (at<RUIDO) {
							t=0;
						}
						///
						pistaMicro.buffer.writeFloat(t);
						if (true) pistaMicro.buffer.writeFloat(t);
					}
					barraProgreso.scaleX=(pistaMicro.getPosicion()/grabarLimite); // maximo "grabarLimit" segundos
					if (pistaMicro.getDuracion()>grabarLimite) {
						grabar=false;
						barraProgreso.scaleX=1;
					}
					barraProgresoFin.scaleX=barraProgreso.scaleX;
				}
			}
		}
		//*/
	
		/*
		public function compruebaEmail(e:Event=null) {
			nombre=txtNombre.text;
			direccion=txtEmail.text;
			if (txtEmail2.visible) direccion=txtEmail.text+"@"+txtEmail2.text;
			txtAlertaNombre.visible=false;
			txtAlertaEmail.visible=false;
			
			if (nombre.length<1) {
				// nombre NO valido
				txtAlertaNombre.visible=true;
				txtNombre.text="";
				txtNombre.setSelection(0,0);
				stage.focus=txtNombre;
				return;
			}
			
			var arroba:Number=direccion.indexOf("@");
			var punto:Number=direccion.indexOf(".",arroba+1);
			if (!CONFIG::STAND && arroba>0 && punto!=-1 && punto<(direccion.length-1)) { // en la web
				// mail valido ( una letra o mas, @, una letra o mas, punto, y una letra o mas
				// enviar
				avanzaEstado();
			} else if (CONFIG::STAND && direccion.length>1) { // en los Stands
				// con que mail tenga algo me vale (sin contar la @, que entra automaticamente)
				// enviar
				avanzaEstado();
			} else { // mail NO valido
				txtAlertaEmail.visible=true;
				txtEmail.text="";
				txtEmail.setSelection(0,0);
				stage.focus=txtEmail;
				return;
			}
			
		}

		public function tecla(e:KeyboardEvent=null) {
			if (e.keyCode==Keyboard.Q && e.ctrlKey) {
				// salir
				System.exit(0);
			} else if (e.keyCode==Keyboard.ENTER && e.currentTarget!=stage) {
				trace(stage.focus);
				if (stage.focus==txtNombre) {
					stage.focus=txtEmail;
				} else if (stage.focus==txtEmail) {
					if (txtEmail2.visible) {
						stage.focus=txtEmail2;
					} else {
						// avanzar
						compruebaEmail();
					}
				} else if (stage.focus==txtEmail2) {
					// avanzar
					compruebaEmail();
				}
			} else if (e.keyCode==Keyboard.ESCAPE) {
				// do-nothing
				trace("ESC");
				e.preventDefault();
				TweenNano.to(this,0.01,{onComplete:function(){stage.displayState=StageDisplayState.FULL_SCREEN_INTERACTIVE;} });
				//stage.displayState=StageDisplayState.FULL_SCREEN_INTERACTIVE;
			}
		}
		
		public function teclaUp(e:KeyboardEvent=null) {
			if (e.keyCode==Keyboard.ESCAPE) {
				// do-nothing
				trace("ESC");
				e.preventDefault();
				TweenNano.to(this,1,{onComplete:function(){stage.displayState=StageDisplayState.FULL_SCREEN_INTERACTIVE;} });
				stage.displayState=StageDisplayState.FULL_SCREEN_INTERACTIVE;
			}
		}
		//*/
		
		
		public function toFixed3(i:Number):Number {
			// devuelve numero solo entere, que los 3 ultimos digitos corresponden a 3 decimales
			return Math.floor(i*1000);
		}
		
		public function enviarPiezas(e:Event=null) {
			// recopilar parametros (p0=estilo, p1...p6)
			// p0=estilo
			// p1=area
			var p_estilo:Number=estiloMusica-1; // (1..5) => (0..4)
			var p_area:Number=toFixed3(analizador.rArea);	
			var p_contorno:Number=toFixed3(analizador.rContorno);
			var p_palma:Number=toFixed3(analizador.rAnchoPalma);
			var p_l0:Number=toFixed3(analizador.rLargo0);
			var p_a0:Number=toFixed3(analizador.rAncho0);
			var p_l1:Number=toFixed3(analizador.rLargo1);
			var p_a1:Number=toFixed3(analizador.rAncho1);
			var p_l2:Number=toFixed3(analizador.rLargo2);
			var p_a2:Number=toFixed3(analizador.rAncho2);
			var p_l3:Number=toFixed3(analizador.rLargo3);
			var p_a3:Number=toFixed3(analizador.rAncho3);
			var p_l4:Number=toFixed3(analizador.rLargo4);
			var p_a4:Number=toFixed3(analizador.rAncho4);
			
			// sonido grabado en pistaMicro
			// montar WAV (agregando cabecera)			
			var fileWav:ByteArray=new ByteArray();
			fileWav.endian=Endian.LITTLE_ENDIAN;
			fileWav.writeUTFBytes("RIFF");
			pistaMicro.buffer.position=0;
			var pistaSize:uint=(pistaMicro.buffer.length/4);  // raw lenght(bytes)  /4 samples(stereo floats)   /2 samples(floats)  *2 bytes (16bit) *2 bytes (stereo)
			fileWav.writeUnsignedInt(pistaSize+36); // size = buffer.length + 36
			fileWav.writeUTFBytes("WAVEfmt ");
			fileWav.writeInt(16);
			fileWav.writeShort(1); // pcm
			fileWav.writeShort(1); // 1-mono 2-stereo
			fileWav.writeInt(44100); // sample rate
			fileWav.writeInt(44100*2*1); // byte rate (sample*2bytes*2stereo); *1mono
			fileWav.writeShort(2); // 4bytes : 16 bits/stereo :: 2bytes 16bits/mono
			fileWav.writeShort(16); // bits per sample 16bits
			fileWav.writeUTFBytes("data");
			fileWav.writeInt(pistaSize);	
			var temp:Number;
			for (var i:uint = 0;i<pistaMicro.buffer.length/8;i++) {
				temp=Math.floor(pistaMicro.buffer.readFloat()*(65535/2));
				fileWav.writeShort(temp);
				pistaMicro.buffer.readFloat(); // para saltarme el stereo
			}
			
			// comprimir en zip
			var zipOutput:ZipOutput = new ZipOutput();
			var zipEntry:ZipEntry = new ZipEntry("audio.wav");
			zipOutput.putNextEntry(zipEntry);
			zipOutput.write(fileWav); // pistaMicro.buffer
			zipOutput.closeEntry();
			zipOutput.finish();
			
			trace("buffer.lentgh: "+pistaMicro.buffer.length);
			trace("wav size: "+(pistaSize+36+8));
			trace("zip length: "+zipOutput.byteArray.length);
			
			// bytes a enviar: zipOutput.byteArray;
			
			// enviar
			var comunicacion:URLLoader = new URLLoader();
			comunicacion.addEventListener(Event.COMPLETE, respuestaServidor);
			comunicacion.addEventListener(IOErrorEvent.IO_ERROR, errorServidor);
			comunicacion.addEventListener(SecurityErrorEvent.SECURITY_ERROR, errorServidor);
			var parametros:String;
			trace("estiloMusica = "+estiloMusica);
			if (estiloMusica==6) {
				//parametros = "?p0=0&p1=0"; // enviamos la voz, patron 0 (solo 1 vez), base 0 = ballantines
				var myPattern:RegExp = / /g; 
				nombre=nombre.replace(myPattern,"_");
				parametros = config.mezclaBallantines+"?nombre="+nombre+"&mail="+direccion;
			} else {
				parametros = config.mezclaPistas+"?p_estilo="+p_estilo+"&p_area="+p_area+"&p_contorno="+p_contorno+"&p_palma="+p_palma+"&p_l0="+p_l0+"&p_a0="+p_a0+"&p_l1="+p_l1+"&p_a1="+p_a1+"&p_l2="+p_l2+"&p_a2="+p_a2+"&p_l3="+p_l3+"&p_a3="+p_a3+"&p_l4="+p_l4+"&p_a4="+p_a4;
				// enviamos la voz, p0=base (1..), y resto de pistas (1..5)=(1..)
			}
			trace("params: "+parametros);
			var destino:URLRequest=new URLRequest(config.server+parametros);
			trace("URLRequest: "+destino.url);
			destino.contentType = 'application/octet-stream';
			destino.method = URLRequestMethod.POST;
			zipOutput.byteArray.position=0;
			destino.data=zipOutput.byteArray;
			comunicacion.load(destino);
		}
		
		public function respuestaServidor(e:Event) {
			trace("servidor responde: "+(e.target as URLLoader).data);
			codigoFinal=(e.target as URLLoader).data;
			urlFinal=config.server+config.salida+codigoFinal+".mp3";
			if (codigoFinal=="-") urlFinal="";
			if (codigoFinal!="-") {
				avanzaEstado();
			} else {
				// se ha producido algun error
				errorServidor();
			}
			//avanzaAfin();
		}
		
		public function errorServidor(e:Event=null) {
			// se ha producido algun error
				txtAlerta.visible=true;
				TweenNano.delayedCall(3,retrocedeEstado);
		}
		
		public function escucharResultado(e:Event=null) {
			// cargar y escuchar musica
			if (sEstiloPreview!=null) sEstiloPreview.stop();
			var s:Sound=new Sound(new URLRequest(urlFinal));
			sEstiloPreview=s.play();
			if (bContinuar!=null) bContinuar.visible=true;
			if (videoDecoracion!=null) videoDecoracion.gotoAndPlay(1);
		}
		
		public function saltarAweb(e:Event=null) {
			trace("SALTO A URL");
			navigateToURL(new URLRequest(config.server+"codigo.php?codigo="+codigoFinal));
			//tCodigo.htmlText="<a href='"+config.server+"codigo.php?codigo="+codigoFinal+"'>"+codigoFinal+"</a>";
		}
		
	} // class
	
} // package
