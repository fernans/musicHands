package  {
	
	import flash.display.MovieClip;
	import flash.display.Graphics;
	import flash.utils.ByteArray;
	import flash.utils.Endian;
	import flash.media.Sound;
	import flash.net.URLRequest;
	import flash.events.Event;
	import flash.events.SampleDataEvent;
	import flash.events.ProgressEvent;
	import flash.events.EventDispatcher;
	import flash.events.IOErrorEvent;
	import flash.utils.Timer;
	import flash.events.TimerEvent;
	//import flash.filesystem.File;
	//import flash.filesystem.FileStream;
	//import flash.filesystem.FileMode;
	
	public class Pista extends MovieClip {
		
		public var buffer:ByteArray=null;
		public var volumen:Number=1;
		public var mute:Boolean=false;
		public var ready:Boolean=true;
		public var libre:Boolean=true;
		
		//public var listaUsos:Array;
		//public var radio:Number=50;
		//public var grosor:Number=10;
		//public var color:Number=0xff0000;
		
		//public var controlador:ControlPista=null;
		
		// carga de audios externos
		public var sourceSound:Sound;
		public var tempBuffer:ByteArray;
		
		// mezclas y sumas (por partes)
		private var origen:ByteArray;
		private var origenPista:Pista;
		private var origen_pos:Number;
		private var out_pos:int;
		private var inp_pos:int;
		private var count:uint;
		
		
		public function Pista(duracion:Number=0) {
			// constructor code
			reset(duracion)
		}
		
		public function reset(duracion:Number=0) {
			if (duracion==-1 && buffer!=null) duracion=buffer.length/8;
			ready=false;
			buffer=new ByteArray();
			for (var i:int=0;i<duracion;i++) buffer.writeFloat(0);
			volumen=1;
			//listaUsos=new Array();
			mute=false;
			libre=true;
			//redibujar();
			ready=true;
		}
		
		public function getDuracion():Number {
			if (buffer!=null) return ((buffer.length/8)/44100); // devuelve en segundos
			else return 0;
		}
		
		public function getPosicion():Number {
			if (buffer!=null) return ((buffer.position/8)/44100); // devuelve en segundos
			else return 0;
		}
		
		// copia / asignacion de pista
		public function mix(origenP:Pista, pos:Number=0) {
			if (!origenP.libre) { // las vacias no cuesta copiarlas (no cuentan)
				ready=false;
	
				origen=origenP.buffer;
				origen.position=0;
				buffer.position=0;
				origen_pos=pos;
				out_pos=pos*4;
				inp_pos=0;
				count=origen.bytesAvailable;
	
				// iniciar mezcla por partes
				var t:Timer=new Timer(5);
				t.addEventListener(TimerEvent.TIMER,mixPart);
				t.start();
			}
		}
		
		public function mixPart(e:TimerEvent) {
			var parcial:int=4096*4*2;
			while (count>0 && parcial>0) {
				if (out_pos>=buffer.length) {
					out_pos=0; // volver a pisar el inicio
				}
				buffer[out_pos]=origen[inp_pos];
				out_pos++;inp_pos++;
				count--;
				parcial--;
			}
			
			if (count==0) { // fin
				(e.target as Timer).stop();
				//listaUsos.push({ini:(origen_pos*4/buffer.length), fin:(((origen_pos*4)+origen.length)/buffer.length)});
				libre=false;
				//redibujar();
				
				ready=true;
			}
		}
		
		
		// copia / suma de pistas (con volumen)
		public function suma(_origen:Pista) {
			ready=false;
			
			if (!_origen.libre) {
				origenPista=_origen;
				buffer.position=0;
				origenPista.buffer.position=0;
				tempBuffer=new ByteArray();

				var sample:Number;
				var vol:Number=origenPista.volumen;
				while (buffer.bytesAvailable>0 && origenPista.buffer.bytesAvailable>0) {
					sample=buffer.readFloat()+(origenPista.buffer.readFloat()*vol);
					if (sample>1) sample=1;
					if (sample<-1) sample=-1;
					tempBuffer.writeFloat(sample);
					//parcial--;
				}

				//for (var i:int=0;i<origenPista.listaUsos.length;i++)
				//	listaUsos.push(origenPista.listaUsos[i]);
				
				origenPista.reset(-1);
				origenPista.libre=true;
				
				buffer=tempBuffer;
				
				//redibujar();
				libre=false;
				ready=true;
			}
		}
		
		
		// carga externa
		public function load(url:String) {
			if (url!=null && url!="") { // si no hay url, no cargo nada
				ready=false;
				// comprobar si carga de MP3 o RAW
				//var i:Number=url.indexOf(".mp3");
				//if (i<0) i=url.indexOf(".MP3");
			
				//if (i<0) loadRaw(url); // no es mp3, carga raw
				//else {
					// continuo con carga MP3 (por partes
					sourceSound = new Sound();
					sourceSound.addEventListener(Event.COMPLETE, copiaSonido);
					sourceSound.addEventListener(IOErrorEvent.IO_ERROR,errorHandler); // error (url no encontrado)
					sourceSound.load(new URLRequest(url));
				//}
			}
		}
		
		public function errorHandler(e:IOErrorEvent) {
			trace("Error cargando pista: "+e.text);
			libre=true;
			ready=true;
		}
		
		public function copiaSonido(e:Event) {
			tempBuffer=new ByteArray();
			var temp:Sound=new Sound();
			temp.addEventListener(SampleDataEvent.SAMPLE_DATA, processSound);
    		temp.play();
		}

		function processSound(e:SampleDataEvent):void
		{
			var t:ByteArray=new ByteArray();
			sourceSound.extract(t,4096);
			if (t.length>0) {
				tempBuffer.writeBytes(t);
				for (var i:int=0;i<4096;i++) e.data.writeFloat(0); //sacar silencio
			} else {
				// copiar sonido TOTAL del tempBuffer al buffer principal
				buffer=new ByteArray();
				buffer.writeBytes(tempBuffer);
				buffer.position=0;
				trace("cargado: "+buffer.length+" ("+sourceSound.url+")");
				(e.target as Sound).removeEventListener(SampleDataEvent.SAMPLE_DATA, processSound);
				//listaUsos.push({ini:0, fin:1}); redibujar();
				libre=false;
				ready=true;
				dispatchEvent(new Event(Event.COMPLETE));
			}
		}
		
		public function playPista(e:Event=null) {
			buffer.position=0;
			trace("grabado: "+buffer.bytesAvailable);
			var temp:Sound=new Sound();
			temp.addEventListener(SampleDataEvent.SAMPLE_DATA, playSound);
			temp.play();
			
		}
		
		public function stopPista(e:Event=null) {
			buffer.position=buffer.length;	// salto al final del buffer
			// si estaba en play... el solo se detendrá
		}
		
		private function playSound(e:SampleDataEvent):void {
			if (buffer.bytesAvailable>=(4096*4)) {
				for (var i:int=0;i<4096;i++) e.data.writeFloat(buffer.readFloat());
				dispatchEvent(new ProgressEvent(ProgressEvent.PROGRESS));
			}
			else {
				// devolver el audio que quede... mas el resto en silencios
				var resto:Number=4096-(buffer.bytesAvailable/4);
				while (buffer.bytesAvailable) e.data.writeFloat(buffer.readFloat());
				for (;resto>0;resto--) e.data.writeFloat(0);
				// parar
				(e.target as Sound).removeEventListener(SampleDataEvent.SAMPLE_DATA, playSound);
				dispatchEvent(new ProgressEvent(ProgressEvent.PROGRESS));
				dispatchEvent(new Event(Event.COMPLETE));
			}
		}
		
		/*
		public function loadRaw(url:String) {
			// leer de disco
			buffer=new ByteArray();
			var f:File=File.applicationDirectory;
			f=f.resolvePath(url);
			if (f.exists) { // ruta valida
				var fs:FileStream=new FileStream();
				fs.open(f,FileMode.READ);
				fs.readBytes(buffer);
				//buffer.writeBytes(fs);
				fs.close();
				trace("cargado raw: "+buffer.length+" ("+f.url+")");
				listaUsos.push({ini:0, fin:1}); redibujar();
				libre=false;
			} else {
				trace("no existe :"+f.url);
				// ruta no existe (pista queda vacia)
				libre=true;
			}
			ready=true;
			dispatchEvent(new Event(Event.COMPLETE));
		}
		//*/
		
		/*
		// redibujar grafico
		public function redibujar() {
			var g:Graphics=this.graphics;
			g.clear();
			g.lineStyle(grosor,color,1);
			for (var i:int=0;i<listaUsos.length;i++) {
				var t:Object=listaUsos[i];
				var tini:Number=t.ini;
				var tfin:Number=t.fin;
				if (tini>tfin) { // swap
					draw_arc(this,0,0,radio,(tini*360)-90,(360)-90,1);
					draw_arc(this,0,0,radio,-90,(tfin*360)-90,1);
				} else draw_arc(this,0,0,radio,(tini*360)-90,(tfin*360)-90,1);
			}
			if (controlador!=null) controlador.barra.alpha = (libre)?0:1;
		}
		
		public function draw_arc(movieclip,center_x,center_y,radius,angle_from,angle_to,precision) {
			var deg_to_rad=0.0174532925;
			var angle_diff=angle_to-angle_from;
			var steps=Math.round(angle_diff*precision);
			var angle=angle_from;
			var px=center_x+radius*Math.cos(angle*deg_to_rad);
			var py=center_y+radius*Math.sin(angle*deg_to_rad);
			movieclip.graphics.moveTo(px,py);
			for (var i:int=1; i<=steps; i++) {
				angle=angle_from+angle_diff/steps*i;
				movieclip.graphics.lineTo(center_x+radius*Math.cos(angle*deg_to_rad),center_y+radius*Math.sin(angle*deg_to_rad));
			}
		}
		//*/

	}
	
}
