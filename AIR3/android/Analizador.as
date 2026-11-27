package  {
	import flash.display.Bitmap;
	import flash.display.BitmapData;
	import flash.geom.Point;
	import flash.geom.Rectangle;
	import flash.display.Graphics;
	import flash.display.MovieClip;
	import flash.text.TextField;
	
	public class Analizador {

		public var histograma:Bitmap;
		public var overlay:MovieClip;
		private var hh:BitmapData;
		
		public var tInfo:TextField;
		
		private const AREACENTRAL=0.45;  	// % de margen desde el borde (que no cuenta en la interior) - por ambos lados
		private const AREAEXTERNA=0.25;		// % de margen desde el borde (que cuenta como exterior) - por ambos lados
		private const ZONAGIRO=4;
		private const PASOS_PROXIMOS=10;
		private const UMBRAL_DIF=0.75;		// 1 se aceptan mas pixels (pueden ser mas distintos del centro)... 0 se aceptan menos pixels (tienen que ser mas iguales al centro)
		private const ANGULO_INI=180-20;			// angulo inicial para buscar 1er maximo // empieza a la derecha (0).. hacia abajo (CW) // a partir de 180-45 = 135º
		
		public var ready:Boolean=false;
		public var rArea:Number=0;	// Area de la mano (%) // CUIDADO, cuenta todos los pixeles umbralizados (fuera de la mano tambien)
		public var rContorno:Number=0; // contorno (%) comparado con contorno de un circulo de area rArea
		// largo de los dedos (en pixeles) puede variar segun imagen y tamaño de la mano (usar solo para comparaciones relativas entre ellos)
		public var rLargo0:Number=0;
		public var rLargo1:Number=0;
		public var rLargo2:Number=0;
		public var rLargo3:Number=0;
		public var rLargo4:Number=0;
		// ancho de los dedos (en pixels) puede variar segun imagen y tamaño de la mano (usar solo para comparaciones relativas)
		// ancho del dedo 0 (gordo) puede ser erronea
		public var rAncho0:Number=0;
		public var rAncho1:Number=0;
		public var rAncho2:Number=0;
		public var rAncho3:Number=0;
		public var rAncho4:Number=0;
		// ancho de la palma (% a la imagen) (mide distancia desde base dedo1 y base dedo4)
		public var rAnchoPalma:Number=0;
	
	
		// codigos de colores
		public const color_hist_fondo=0x000000;
		public const color_hist_barras=0x0000fe;
		public const color_hist_media=0x0000ff;
		public const color_hist_desvtip=0x53738c;
		public const color_hist_barrasint=0x011240;
		public const color_hist_mediaint=0x0000ff;
		public const color_hist_mediaext=0x0000ff;
		
		public const color_fondo=0x000000;  // obligado
		public const color_area=0x0058D1; //00113f;
		
		public const color_contornopixel=0x52728b;
		public const color_contornosuave=0xffffff;
		public const color_centro=0x99ccff;
		
		public const color_maximos=0xffffff;
		public const color_agrupados=0x0000fe;
		public const color_maxfinal=0xffffff;
		public const color_maxfinal2=0xffffff;
		
		public const color_desdepuntas=0xff0000;
		public const color_desdehuecos=0x00ccfe;
		public const color_base=0x99ccfe;
		public const color_manofinal=0xccccfe;
	
		public function Analizador() {
			// constructor code
			hh=new BitmapData(255*3*2,200,false);
			histograma=new Bitmap(hh,"auto",true);
			overlay=new MovieClip();
		}
		
		public function analizarImagen(im:BitmapData):Boolean {
			ready=false;	// indicar que los resultados no son validos
			
			// variables de uso general
			var i,j,v:Number;
			var p,r,g,b,gr:uint;
			trace("---------------------");
			
			trace("histograma");
			// HISTOGRAMA
			var hist:Array=new Array();
			var histInterior:Array=new Array();
			var histExterior:Array=new Array();
			var media:Number=0;
			var mediaInterior:Number=0,mediaExterior:Number=0;
			var valorMax:Number=0, valorMaxExterior:Number=0, valorMaxInterior:Number=0;
			var cxi,cxf,cyi,cyf:Number; // margenes de la zona central
			cxi=Math.floor(im.width*AREACENTRAL); cxf=im.width-cxi;
			cyi=Math.floor(im.height*AREACENTRAL); cyf=im.height-cyi;
			var exi,exf,eyi,eyf:Number; // margenes de la zona externa
			exi=Math.floor(im.width*AREAEXTERNA); exf=im.width-exi;
			eyi=Math.floor(im.height*AREAEXTERNA); eyf=im.height-eyi;
			for (i=0;i<255*3;i++) {hist.push(0);histInterior.push(0);histExterior.push(0);}	// iniciar en cero
			for (i=0;i<im.height;i++) {
				for (j=0;j<im.width;j++) {
					p=im.getPixel(j,i);
					r = (p & 0xFF0000) >> 16;
					g = (p & 0x00FF00) >> 8;
					b = (p & 0x0000FF);
					gr=r+g+b;
					hist[gr]=hist[gr]+1;
					media+=(gr);	// para calculo de la media
					// sumar media central, para determinar modo, blancos o negros
					if (j>=cxi && j<=cxf && i>=cyi && i<=cyf) {
						histInterior[gr]=histInterior[gr]+1;
						mediaInterior+=(gr);
						if (histInterior[gr]>valorMaxInterior) valorMaxInterior=histInterior[gr];
					}
					// sumar media exterior, para determinar modo, blancos o negros
					if (j<=exi || j>=exf || i<=eyi || i>=eyf) {
						histExterior[gr]=histExterior[gr]+1;
						mediaExterior+=(gr);
						if (histExterior[gr]>valorMaxExterior) valorMaxExterior=histExterior[gr];
					}
					// buscar valorMax, para luego normalizar
					if (hist[gr]>valorMax) valorMax=hist[gr];
				}
			}
			
		
			
			trace("calculo de medias");
			// calculo de medias (y establecer corte por abajo/arriba... busqueda de blancos/negros)
			//mediaExterior=Math.floor(mediaExterior / ((im.height*im.width)-((exf-exi+1)*(eyf-eyi+1))) );
			//media=Math.floor(media/(im.height*im.width));
			//mediaInterior=Math.floor(mediaInterior/((cxf-cxi+1)*(cyf-cyi+1)) );
			// calcular medias, ponderando por cantidad de pixeles (histogram)
			media=0;
			mediaExterior=0;
			mediaInterior=0;
			for (i=0;i<255*3;i++) {
				media+=i*hist[i];
				mediaInterior+=i*histInterior[i];
				mediaExterior+=i*histExterior[i];
			}
			media=Math.floor(media/(im.height*im.width));
			mediaExterior=Math.floor(mediaExterior / ((im.height*im.width)-((exf-exi+1)*(eyf-eyi+1))) );
			mediaInterior=Math.floor(mediaInterior/((cxf-cxi+1)*(cyf-cyi+1)) );
			
			var down:Boolean=false; // para determinar si buscar blancos, o negros
			//if ((Math.abs(mediaExterior-mediaInterior)*2/media)<0.5) {
			//	trace("diferencia de medias... pequeña: "+(Math.abs(mediaExterior-mediaInterior)*2/media));
			//	if (mediaInterior>media) down=true; else down=false;
			//} else	if (mediaInterior>mediaExterior) down=true; else down=false;	// cortar parte + o -, segun media
			if (mediaInterior>mediaExterior) down=true; else down=false;
			trace("medias: "+media+"     int: "+mediaInterior+"     ext: "+mediaExterior);
			
			trace("calculo desviacion tipica");
			// calculo desviacion tipica respecto de la zonta central
			var desv:Number=0;
			var desvExterior:Number=0;
			var desvInterior:Number=0;
			for (i=0;i<im.height;i++) {
				for (j=0;j<im.width;j++) {
					p=im.getPixel(j,i);
					r = (p & 0xFF0000) >> 16;
					g = (p & 0x00FF00) >> 8;
					b = (p & 0x0000FF);
					gr=r+g+b;
					desv+=Math.abs(gr-media);
					desvExterior+=Math.abs(gr-mediaExterior);
					desvInterior+=Math.abs(gr-mediaInterior);
				}
			}
			desv=(desv/(im.height*im.width));
			desvExterior=(desvExterior/(im.height*im.width));
			desvInterior=(desvInterior/(im.height*im.width));
		
		
			trace("pintar histograma");
			// pintar histograma
			hh.fillRect(new Rectangle(0,0,hh.width,hh.height),color_hist_fondo);
			for (i=0;i<hist.length;i++) {
				hh.fillRect(new Rectangle(i*2,200-(hist[i]*200/valorMax),1,(hist[i]*200/valorMax)),color_hist_barras);
			}
			hh.fillRect(new Rectangle(media*2,0,1,200),color_hist_media);				// media
			hh.fillRect(new Rectangle((media+(0.5*desv))*2,0,1,200),color_hist_desvtip);		// desv. + (85%)
			hh.fillRect(new Rectangle((media-(0.5*desv))*2,0,1,200),color_hist_desvtip);		// desv. - (85%)
			hh.fillRect(new Rectangle((media+(0.25*desv))*2,0,1,200),color_hist_desvtip);	// 1.5*desv. + (92%)
			hh.fillRect(new Rectangle((media-(0.25*desv))*2,0,1,200),color_hist_desvtip);	// 1.5*desv. - (92%)
			if (down) hh.fillRect(new Rectangle(media*2,0,(hist.length-media)*2,2),color_hist_media);
			if (!down) hh.fillRect(new Rectangle(0,0,media*2,2),color_hist_media);
			
			
			for (i=0;i<histInterior.length;i++) {
				hh.fillRect(new Rectangle(i*2+1,200-(histInterior[i]*200/valorMaxInterior),1,(histInterior[i]*200/valorMaxInterior)),color_hist_barrasint);
			}
			hh.fillRect(new Rectangle(mediaInterior*2,50,1,150),color_hist_mediaint);				// mediaInterio
			hh.fillRect(new Rectangle(mediaExterior*2,150,1,50),color_hist_mediaext);				// mediaExt
		

			trace("umbralizar: determinar corte");
			// umbralizar imagen
			var umbral:Number; // umbral de corte
			// determinar umbral de corte (en enteros de desv.tipica)
			umbral=UMBRAL_DIF;	
			
			/*
			if (desv>(hist.length*0.25)) { // con una desviacion tipica muy alta...
				trace("desviacion tipica alta... usando umbral menor");
				umbral=0.25;	// ante desviacion tipica muy alta, umbral en 0.5 desv.tip
				hh.fillRect(new Rectangle(media+(0.5*desv),0,1,200),0xFFFF00); // pintar 1/2 desv.+
				hh.fillRect(new Rectangle(media-(0.5*desv),0,1,200),0xFFFF00); // pintar 1/2 desv.-
			}
			//*/
			var valor:Number=0;	// no puedo usar gr, porque es UNSIGNED int
			cxi=im.width/2; cyi=im.height/2;	// coordenadas del centro, para atenuacion
			trace("umbralizar");
			for (i=0;i<im.height;i++) {
				for (j=0;j<im.width;j++) {
					p=im.getPixel(j,i);
					r = (p & 0xFF0000) >> 16;
					g = (p & 0x00FF00) >> 8;
					b = (p & 0x0000FF);
					gr=r+g+b;
					/*
					valor=Math.floor(((gr-mediaExterior)/desvExterior)*64);	// calc. desv.tipica (respecot al exterior)
					//valor=Math.floor(((gr-mediaInterior)/desvInterior)*64);	// calc. desv.tipica (respecto al interior
					
					if (down && valor<0) valor=0;	// recorte por abajo (eliminar negros)
					else if (!down && valor>0) valor=0;	// recorte por arriba (eliminar blancos)
					valor=Math.abs(valor);	// distancia absoluta (+ o -)
					//atenuar al alejarnos del centro
					gr=Math.floor(valor*(1-((Math.abs(cxi-j)+Math.abs(cyi-i))/(cxi+cyi))) );
					// umbralizar por desv.tipica
					if (gr>(umbral*64)) gr=255 else gr=0; // si eres distinto del exterior, te acepto
														  // si eres parecido al interior, te acepto
					//*/
					
					//*
					var difInt:Number=Math.abs(Math.floor(((gr-mediaInterior))*64));
					var difExt:Number=Math.abs(Math.floor(((gr-mediaExterior))*64));
					//diferenciar al acercarnos al centroatenuar al alejarnos del centro
					//difExt=Math.floor(difExt*(1-((Math.abs(cxi-j)+Math.abs(cyi-i))/(cxi+cyi))) );
					//difExt*=1-((Math.abs(j-(im.width/2))/(im.width/2)*Math.abs(i-(im.height/2))/(im.height/2))*1);   //  (reduzco difExt fuera) 0..1 (fuera..dentro)
					//difInt*=(Math.abs(j-(im.width/2))/(im.width/2)*(im.width/2)*Math.abs(i-(im.height/2))/(im.height/2));   //  (tolero mas en el centro) 1..0 (fuera..dentro)
					
					if (difInt<(difExt*umbral)) gr=color_area else gr=color_fondo;
					//*/
					
					im.setPixel(j,i,gr);
				}
			}
			
			
			trace("erosion y centroide");
			// erosion, area y centroide
			var area:uint=0;
			var centrox:Number=0;
			var centroy:Number=0;
			for (i=0;i<im.height;i++) {
				for (j=0;j<im.width;j++) {
					p = im.getPixel(j,i);
					// erosion
					if (p!=0) { // algo
						if  ( (im.getPixel(j-1,i)==0 && im.getPixel(j+1,i)==0) || (im.getPixel(j,i-1)==0 && im.getPixel(j,i+1)==0) ) { // rodeado de nada (en H o V)
							p=color_fondo; // fondo (negro)
						}
					}
					im.setPixel(j,i,p);
					if (p!=0) { // AREA y centroide
						centrox+=j;
						centroy+=i;
						area++;
					}
				} // for j
			} // for i
			// centroide
			centrox=Math.floor(centrox/area);
			centroy=Math.floor(centroy/area);
			
			
			trace("gusano, buscar inicio");
			// contorno (por gusano)
			// busqueda de punto inicial para gusano 
			// desde centroide... en direccion al centro de la imagen
			var gx:Number=centrox;
			var gy:Number=centroy;
			var agx:Number=0,agy:Number=0;
			var gd:Number=2; // 0 arr, 1 der, 2 abj, 3 izq (siempre mod4 %4)
			if (Math.abs(gx-im.width/2)>Math.abs(gy-im.height/2)) {
				if (gx>(im.width/2)) {agx=-1;gd=1;} else {agx=1;gd=3;}
			} else {
				if (gy>(im.height/2)) {agy=-1;gd=2} else {agy=1;gd=0;}
			}
			if (im.getPixel(gx,gy)!=0) { // buscar desde dentro
				while (gx>=0 && gx<im.width && gy>=0 && gy<im.height && im.getPixel(gx,gy)!=0) 
					{gx+=agx; gy+=agy;} // sigo dentro, busco hacia el centro 
				gx-=agx; gy-=agy; // he salido... ultimo pixel bueno conocido, el anterior
			} else { // buscar desde fuera
				gd+=2; // empezar en sentido contrario (que si estabamos ya dentro)
				if (gd>3) gd-=4;
				while (gx>=0 && gx<im.width && gy>=0 && gy<im.height && im.getPixel(gx,gy)==0) 
					{gx+=agx; gy+=agy;} // sigo fuera, busco hacia el centro
				// he entrado... ultimo pixel bueno conocido, el actual
			}
			gd+=gusanoGira(gx,gy,im,gd);
			// normalizar direccion
			if (gd<0) gd+=4;
			if (gd>3) gd-=4;
			
			trace("gusano, inicio camino");
			// camino de gusano
			var gix:Number=gx; // guardo valores iniciales para saber cuando he cerrado el circulo
			var giy:Number=gy;
			var gid:Number=gd;
			var camino:Array=new Array();
			var caminoX:Array=new Array();
			var caminoY:Array=new Array();
			var contorno:uint=0;
			var cmax:Number=2*Math.PI*Math.sqrt(area/Math.PI); // contorno maximo (segun area) // contorno de un circulo
			for (contorno=0;contorno<(cmax*4);contorno++) {
				gd+=gusanoGira(gx,gy,im,gd);
				// normalizar direccion
				if (gd<0) gd+=4;
				if (gd>3) gd-=4;
				// mover nueva direccion
				switch(gd) {
					case 0:	gy--; break;
					case 1:	gx++; break;
					case 2:	gy++; break;
					case 3:	gx--; break;
					default: break;
				}
				// guardar camino
				camino.push(gd);
				caminoX.push(gx);
				caminoY.push(gy);
				// pintar camino de gusano
				//im.setPixel(gx,gy,color_contornopixel); // camino en verde
				
				//if (contorno==10) im.setPixel(gx,gy,0xFF0000); // camino en verde
				// comprobar fin del contorno
				if (gx==gix && gy==giy) {// && gd==gid) { // hemos vuelto al inicio
					//im.setPixel(gx,gy,0xffffff); // final el blanco
					//im.setPixel(gx+2,gy,0xffffff); // final el blanco
					break;
				}
			} // for pasos de gusano
			
			// comprobar gusano
			if (camino.length<5) {
				trace("ERR: sin camino gusano");
				tInfo.text="sin camino gusano";
				return false;
			}
			trace("camino gusano: "+camino.length);
		
		
			trace("suavizar camino");
			// reducir y suavizar el camino 
			var suaveX:Array=new Array();
			var suaveY:Array=new Array();
			var acumX:Number,acumY:Number;
			var step:Number=10;
			var indexSuave:Number;
			for (i=0;i<camino.length-step+1;i+=step) {
				acumX=acumY=0;
				for (j=0;j<step;j++) {
					indexSuave=i+j;
					if (indexSuave>=camino.length) indexSuave-=camino.length;
					if (indexSuave<0) indexSuave+=camino.length;
					acumX+=caminoX[indexSuave];
					acumY+=caminoY[indexSuave];
				}
				acumX/=step; acumY/=step;
				suaveX.push(acumX);
				suaveY.push(acumY);
			}
			trace("pintar camino suave");
			// pintar camino suave
			var gra:Graphics= overlay.graphics;
			gra.clear();
			gra.lineStyle(1,color_contornosuave);
			gra.moveTo(suaveX[0],suaveY[0]);
			for (i=1;i<suaveX.length;i++) {
				gra.lineTo(suaveX[i],suaveY[i]);
			}
			gra.lineTo(suaveX[0],suaveY[0]);
			
			// comprobar
			if (suaveX.length<1) {
				trace("ERR: sin camino suave");
				tInfo.text="sin camino suave";
				return false;
			}
			
		
			trace("calcular giros");
			// (calcular giros)
			var suave:Array=new Array();
			var ang1:Number,ang2:Number;
			ang2=Math.atan2((suaveY[1]-suaveY[0]),(suaveX[1]-suaveX[0]));
			ang1=Math.atan2((suaveY[0]-suaveY[suaveX.length-1]),(suaveX[0]-suaveX[suaveX.length-1]));
			suave.push((ang2-ang1)*180/Math.PI);
			for (i=1;i<suaveX.length-1;i++) {
				ang1=ang2;
				ang2=Math.atan2((suaveY[i+1]-suaveY[i]),(suaveX[i+1]-suaveX[i]));
				suave.push((ang2-ang1)*180/Math.PI);
			}
			ang1=ang2;
			ang2=Math.atan2((suaveY[0]-suaveY[suaveX.length-1]),(suaveX[0]-suaveX[suaveX.length-1]));
			suave.push((ang2-ang1)*180/Math.PI);
			
			// comprobar
			if (suave.length<1) {
				trace("ERR: sin angulos del camino suave ");
				tInfo.text="sin angulos del camino suave";
				return false;
			}
			
			trace("buscar tramos con giro maximo (y nuevo centroide)");
			// buscar tramos con giro >45 (en absoluto)
			var maximos:Array=new Array();
			var maximosPos:Array=new Array();
			// (y pintarlos)
			// recalculamos un nuevo centroide
			centrox=0;centroy=0;
			// y un minimo de Y, para luego recortar por el lado contrario (abajo)
			// o un maximo de X, para luego recortar por el lado contrario (izquierda)
			var minY:Number=im.height;
			var minX:Number=0;
			var acum:Number=0; // giro acumulado en los proximos ZONAGIRO pasos
			for (i=0;i<suave.length;i++) {
				centrox+=suaveX[i];
				centroy+=suaveY[i];
					if (suaveY[i]<minY) {
						minY=suaveY[i];
						minX=suaveX[i];
					}
				// calcular giro acumulado
				acum=0;
				for (j=-ZONAGIRO;j<=ZONAGIRO;j++) {
					v=i+j;
					if (v<0) v+=suave.length;
					if (v>=suave.length) v-=suave.length;
					acum+=suave[v];
				}
				if (acum>120) {
					//gra.lineStyle(1,color_maximos);
					//gra.drawCircle(suaveX[i],suaveY[i],2);
					maximos.push(new Point(suaveX[i],suaveY[i]));
					maximosPos.push(i);
				}
			}
			centrox/=suave.length;
			centroy/=suave.length;
			//gra.lineStyle(1,color_centro);
			//gra.drawCircle(centrox,centroy,4);
			// altura de recorte
			// probar tambien, directamente desde el centro
			// o desplazando el recorte, tambien en X
			centrox+=((centrox-minX)*.5);
			centroy+=((centroy-minY)*.5);
			
			//gra.lineStyle(1,color_centro);
			//gra.drawCircle(centrox,centroy,2);
			
			// comprobar
			if (maximos.length<1) {
				trace("ERR: sin maximos (>120º) ");
				tInfo.text="sin maximos >120º";
				return false;
			}

		
			trace("agrupar maximos cercanos");
			// eliminar puntos cercanos (agrupar)
			var pc:Point, pn:Point;
			for (i=0;i<maximos.length-1;i++) {
				pc=maximos[i] as Point;
				pn=maximos[i+1] as Point;
				if ( Math.abs(maximosPos[i]-maximosPos[i+1])<PASOS_PROXIMOS ) {
					// unificar ambos
					//gra.lineStyle(1,color_agrupados);
					//gra.drawCircle((pc.x+pn.x)/2,(pc.y+pn.y)/2,2);
					// elimino el primero
					maximos.splice(i,2,new Point((pc.x+pn.x)/2,(pc.y+pn.y)/2));
					maximosPos.splice(i,1); // elimino el 1er indice
					i--;
				}
			}
			// comprobacion en la union final-inicio
			pc=maximos[maximos.length-1] as Point;
			pn=maximos[0] as Point;
			if ( Math.abs(maximosPos[maximos.length-1]-(maximosPos[0]+suave.length))<PASOS_PROXIMOS) {
				// unificar ambos
				//gra.lineStyle(1,color_agrupados);
				//gra.drawCircle((pc.x+pn.x)/2,(pc.y+pn.y)/2,2);
				// elimino el ultimo, y el primero
				maximos.splice(maximos.length-1,1);
				maximos.splice(0,1,new Point((pc.x+pn.x)/2,(pc.y+pn.y)/2));
				maximosPos.splice(maximos.length,1); // elimino el 1er indice (el ultimo)
			}
			
			trace("pintar puntos finales");
			// pintar puntos finales
			//gra.lineStyle(2,color_maxfinal);
			for (i=0;i<maximos.length;i++) {
				pc=maximos[i] as Point;
				//gra.drawCircle(pc.x,pc.y,5);
			}
			
			// comprobar 
			if (maximos.length<1) {
				trace("ERR: sin maximos (tras agrupar) ");
				tInfo.text="sin maximos (tras agrupar)";
				return false;
			}
			

			// quedarnos SOLO con los 5 maximos de interes
			var finalesMax:Array=new Array();
			var finalesMaxPos:Array=new Array();
			trace("buscar primer maximo (por la izquierda)");
			// buscar el primero (por la izquierda)
			var angInicial:Number=ANGULO_INI;
			var index:Number=-1;
			var angMax:Number=370;
			var ang:Number=0;
			for (i=0;i<maximos.length;i++) {
				pc=maximos[i] as Point;
				ang=Math.atan2(pc.y-centroy,pc.x-centrox);
				ang=ang*180/Math.PI;
				if (ang<0) ang+=360; // todos positivos
				if (ang>angInicial && ang<angMax) {
					angMax=ang;
					index=i;
				}
			}
			// comprobar
			if (index<0) {
				trace("ERR: sin maximo final ");
				tInfo.text="sin maximo final";
				return false;
			}
			
			pc=maximos[index] as Point;
			//gra.lineStyle(1,color_maxfinal2);
			//gra.drawCircle(pc.x,pc.y,10);
			finalesMax.push(pc);
			finalesMaxPos.push(maximosPos[index]);
			trace("maximo: ("+maximosPos[index]+") "+pc.x+", "+pc.y+"  : "+angMax);
			
			trace("buscar 4 maximos restantes");
			// seguir buscando los 4 siguientes
			for (i=index+1;(finalesMax.length<5 && i<maximos.length);i++) {
				pc=maximos[i] as Point;
				finalesMax.push(pc);
				finalesMaxPos.push(maximosPos[i]);
				//gra.lineStyle(1,color_maxfinal2);
				//gra.drawCircle(pc.x,pc.y,8);
			}
			trace("buscar 4 maximos restantes (reinicio del buffer)");
			for (i=0;(finalesMax.length<5 && i<index);i++) {	// no vale repetir el primero
				pc=maximos[i] as Point;
				finalesMax.push(pc);
				finalesMaxPos.push(maximosPos[i]);
				//gra.lineStyle(1,color_maxfinal2);
				//gra.drawCircle(pc.x,pc.y,8);
				if (finalesMax.length>=5) break;
			}
			for (i=0;i<finalesMax.length;i++) {
				trace("("+i+") "+finalesMaxPos[i]);
			}
			
			// comprobar
			if (finalesMax.length<5) {
				trace("ERR: sin 5 puntos maximos finales ");
				tInfo.text="sin 5 puntos maximos finales";
				return false;
			}
			
			var finalesMin:Array = new Array();
			var finalesMinPos:Array = new Array();
			
			trace("buscando minimos entre los maximos");
			// buscar minimos "entre" los maximos.
			trace("camino suave: "+suave.length);
			var offset:Number=0; // por si hay que buscar entre el final y el inicio
			for (var dedo=0;dedo<finalesMaxPos.length-1;dedo++) {
				angMax=0; // buscando angulo minimo
				index=-1; // indice de la posicion del angulo menor buscado
				trace("dedo "+dedo+" ("+finalesMaxPos[dedo]+"->"+finalesMaxPos[dedo+1]+")");
				offset=0;
				if (finalesMaxPos[dedo]>finalesMaxPos[dedo+1]) offset=suave.length;
				for (i=finalesMaxPos[dedo];(i-offset)<finalesMaxPos[dedo+1];i++) {
					// calcular giro acumulado
					acum=0;
					for (j=-2;j<3;j++) {
						v=i+j;
						if (v<0) v+=suave.length;
						if (v>=suave.length) v-=offset;
						acum+=suave[v];
					} 
					trace("  ("+i+")  "+acum);
					if (acum<angMax) {
						angMax=acum;
						index=i;
						if (index>=suave.length) index-=offset;
						trace("   ^---^");
					}
				}
				// hueco encontrado en index (con angMax)
				if (index!=-1) {
					trace("encontrado: "+index+" ("+angMax+")");
					finalesMinPos.push(index);
					finalesMin.push(new Point(suaveX[index],suaveY[index]));
				}
			}
			trace(suave.length);
			
			// comprobar
			if (finalesMin.length<4) {
				trace("ERR: sin 4 puntos minimos finales ");
				tInfo.text="sin 4 puntos minimos finales";
				return false;
			}
			
			// BUSCAR LAS BASES DE LOS DEDOS
			// usando punta, direccion a centroide
			// interseccion a minimo, direccion perp.
			var bases:Array=new Array();
			var tP:Point, tB:Point, tDP:Point, tDB:Point, tY:Number, tX:Number;
			for (i=0;i<5;i++) {	// buscar bases de los 5 dedos
				tP=finalesMax[i];	// punta del dedo N
				if (i<3) tB=finalesMin[i]; // base entre dedos N y N+1
				else tB=finalesMin[i-1]; // base entre dedos N-1 y N
				tDP=new Point(centrox-tP.x, centroy-tP.y); // direccion desde tP a centroide
				tDB=new Point(tDP.y,-tDP.x); 	// perpendicular a tDP
				tY=(tDB.y*(tDP.x*tP.y-tDP.y*tP.x+tDP.y*tB.x)-tDB.x*tDP.y*tB.y)/(tDP.x*tDB.y-tDB.x*tDP.y);
				tX=(((tY-tP.y)*tDP.x)/tDP.y)+tP.x;
				bases.push(new Point(tX,tY));
				//gra.lineStyle(2,color_base);
				//gra.drawCircle(tX,tY,2);
			}
			
			trace("pintar mano");
			//pintar mano
			/*
			gra.lineStyle(2,color_desdepuntas);
			for (i=0;i<finalesMax.length;i++) {
				pc=finalesMax[i] as Point;
				gra.moveTo(centrox,centroy);
				gra.lineTo(pc.x,pc.y);
				trace(i+": ("+finalesMaxPos[i]+") "+pc.x+", "+pc.y);
			}
			gra.lineStyle(2,color_desdehuecos);
			for (i=0;i<finalesMin.length;i++) {
				pc=finalesMin[i] as Point;
				gra.moveTo(centrox,centroy);
				gra.lineTo(pc.x,pc.y);
				trace(i+": ("+finalesMinPos[i]+") "+pc.x+", "+pc.y);
			}
			trace("pintar mano final");
			gra.lineStyle(4,color_manofinal);
			pc=finalesMax[0];gra.moveTo(pc.x,pc.y);
			pc=finalesMin[0];gra.lineTo(pc.x,pc.y);
			pc=finalesMax[1];gra.lineTo(pc.x,pc.y);
			pc=finalesMin[1];gra.lineTo(pc.x,pc.y);
			pc=finalesMax[2];gra.lineTo(pc.x,pc.y);
			pc=finalesMin[2];gra.lineTo(pc.x,pc.y);
			pc=finalesMax[3];gra.lineTo(pc.x,pc.y);
			pc=finalesMin[3];gra.lineTo(pc.x,pc.y);
			pc=finalesMax[4];gra.lineTo(pc.x,pc.y);
			//*/
			
			
			// HACER LOS CALCULOS FINALES
			rArea=(100*area)/(im.width*im.height);	// CUIDADO, cuenta todos los pixeles umbralizados (fuera de la mano tambien)
			rContorno=(100*contorno/cmax);
			rLargo0=Point.distance((bases[0] as Point),(finalesMax[0] as Point));
			rLargo1=Point.distance((bases[1] as Point),(finalesMax[1] as Point));
			rLargo2=Point.distance((bases[2] as Point),(finalesMax[2] as Point));
			rLargo3=Point.distance((bases[3] as Point),(finalesMax[3] as Point));
			rLargo4=Point.distance((bases[4] as Point),(finalesMax[4] as Point));
			rAncho0=Point.distance((bases[0] as Point),(finalesMin[0] as Point))*2;
			rAncho1=Point.distance((bases[1] as Point),(finalesMin[1] as Point))*2;
			rAncho2=Point.distance((bases[2] as Point),(finalesMin[2] as Point))*2;
			rAncho3=Point.distance((bases[3] as Point),(finalesMin[2] as Point))*2;
			rAncho4=Point.distance((bases[4] as Point),(finalesMin[3] as Point))*2;
			rAnchoPalma=Point.distance((bases[1] as Point),(bases[4] as Point));
										
			// fin ANALIZAR IMAGEN
			ready=true;	// indicar que los resultados son validos
			return true;
		}
		
		
		public function gusanoGira(gx,gy,im,gd):Number {
			if (gusanoBusca(gx,gy,im,gd-1)) { // buscar en izq
					return -1; // giro a izqu
				} else if (gusanoBusca(gx,gy,im,gd)) {	// else buscar adelante
					return 0; // mantiene la direccion
				} else if (gusanoBusca(gx,gy,im,gd+1)) { // else buscar derecha
					return 1; // giro a derecha
				} else {	// else volver atras (por donde vino)
					return 2; // media vuelta //180º
				}
		}
		
		private function gusanoBusca(gx:Number,gy:Number,im:BitmapData, d:Number):Boolean {
			if (d<0) d+=4;
			if (d>3) d-=4;
			switch (d) { // 0 arr, 1 der, 2 abj, 3 izq (siempre mod4 %4)
				case 0:
					gy--;
					break;
				case 1:
					gx++;
					break;
				case 2:
					gy++;
					break;
				case 3:
					gx--;
					break;
				default:
					break;
			}
			if (gx<0 || gx>=im.width || gy<0 || gy>=im.height) return false;
			return (im.getPixel(gx,gy)!=0);
		}

	}
	
}
