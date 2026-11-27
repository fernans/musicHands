package ballantines;

import java.io.IOException;
import java.io.InputStream;
//import java.io.OutputStream;
import java.util.Vector;

import net.rim.device.api.math.Fixed32;
import net.rim.device.api.script.ScriptableFunction;
import net.rim.device.api.system.Bitmap;
import net.rim.device.api.system.EncodedImage;
import javax.microedition.io.Connector;
import javax.microedition.io.file.FileConnection;

public final class analizarFunction extends ScriptableFunction {
	private ballantinesNamespace namespace;
	
	public analizarFunction(ballantinesNamespace namespac) {
		this.namespace = namespac;
	}
	
	public Object invoke(Object obj, Object[] args) throws Exception
	{
		String ret=new String("inicio");
		try{
		
		namespace.area=new Double(32090);
		namespace.contorno=new Double(327320);
		namespace.anchopalma=new Double(101780);
		namespace.largo0=new Double(3240);
		namespace.ancho0=new Double(51930);
		namespace.largo1=new Double(188930);
		namespace.ancho1=new Double(2370);
		namespace.largo2=new Double(217110);
		namespace.ancho2=new Double(62380);
		namespace.largo3=new Double(191520);
		namespace.ancho3=new Double(7550);
		namespace.largo4=new Double(144170);
		namespace.ancho4=new Double(21990);
		
		EncodedImage image = null;
		// abrir imagen "foto"
		try {
			InputStream oInputStream = null;
			FileConnection fconn = null;
			byte[] jpgfiledata=null;
			
			fconn = (FileConnection)Connector.open(namespace.foto);
			ret="file connection open: "+namespace.foto;
			if (fconn.exists()) {
				ret="file exists";
				jpgfiledata = new byte[(int)fconn.fileSize()];
				oInputStream = (InputStream)fconn.openInputStream();
				oInputStream.read(jpgfiledata, 0, jpgfiledata.length);
				ret="tras leer imagen";
				image = EncodedImage.createEncodedImage(jpgfiledata,0,jpgfiledata.length);
				ret="tras obtener EncodedImagen";
				oInputStream.close();
			}
			fconn.close();
		}
	 	catch (IOException ioe) {
	 		return new Boolean(false);
	 	}

	 	Bits bits=null;
	 	// obtener imagen escalada
	 	if (image!=null) {
	 		int scaleFactorX = Fixed32.div(Fixed32.toFP(image.getWidth()), Fixed32.toFP(640));
	 	    int scaleFactorY = Fixed32.div(Fixed32.toFP(image.getHeight()), Fixed32.toFP(480));
	 		image = image.scaleImage32(scaleFactorX, scaleFactorY);
	 		ret="tras escalar imagen";
	 		Bitmap bmp=image.getBitmap();
	 		ret="tras obtener bitmap: "+bmp.getWidth()+"x"+bmp.getHeight();
	 		// obtener bits de la imagen
	 		bits = new Bits(bmp);
	 		ret="color 0,0 = "+String.valueOf(bits.getPixel(0,0));
	 	}
	 		 	
	 	// analisis de la imagen
	 	if (bits!=null) {
			float AREACENTRAL=0.45f;  	// % de margen desde el borde (que no cuenta en la interior) - por ambos lados
			float AREAEXTERNA=0.25f;	// % de margen desde el borde (que cuenta como exterior) - por ambos lados
			int ZONAGIRO=4;
			int PASOS_PROXIMOS=10;
			float UMBRAL_DIF=0.75f;		// 1 se aceptan mas pixels (pueden ser mas distintos del centro)... 0 se aceptan menos pixels (tienen que ser mas iguales al centro)
			float ANGULO_INI=180-20;	// angulo inicial para buscar 1er maximo // empieza a la derecha (0).. hacia abajo (CW) // a partir de 180-45 = 135º
	 	
			// variables de uso general
			int i,j,v;
			int p,gr; //r,g,b
	 	
			// HISTOGRAMA
			ret="histograma";
			Vector hist=new Vector();
			Vector histInterior=new Vector();
			Vector histExterior=new Vector();
			float media=0;
			float mediaInterior=0f,mediaExterior=0f;
			float valorMax=0f, valorMaxExterior=0f, valorMaxInterior=0f;
			int cxi,cxf,cyi,cyf; // margenes de la zona central
			cxi=(int) Math.floor(bits.w*AREACENTRAL); cxf=bits.w-cxi;
			cyi=(int) Math.floor(bits.h*AREACENTRAL); cyf=bits.h-cyi;
			int exi,exf,eyi,eyf; // margenes de la zona externa
			exi=(int) Math.floor(bits.w*AREAEXTERNA); exf=bits.w-exi;
			eyi=(int) Math.floor(bits.h*AREAEXTERNA); eyf=bits.h-eyi;
			for (i=0;i<255*3;i++) {hist.addElement(new Integer(0));histInterior.addElement(new Integer(0));histExterior.addElement(new Integer(0));}	// iniciar en cero
			for (i=0;i<bits.h;i++) {
				for (j=0;j<bits.w;j++) {
					gr=bits.getPixel(j,i);
					//r = (p & 0xFF0000) >> 16;
					//g = (p & 0x00FF00) >> 8;
					//b = (p & 0x0000FF);
					//gr=r+g+b;
					
					hist.setElementAt(new Integer(((Integer)hist.elementAt(gr)).intValue()+1), gr);
					media+=(gr);	// para calculo de la media
					// sumar media central, para determinar modo, blancos o negros
					if (j>=cxi && j<=cxf && i>=cyi && i<=cyf) {
						histInterior.setElementAt((new Integer(((Integer)histInterior.elementAt(gr)).intValue()+1)),gr);
						mediaInterior+=(gr);
						if (((Integer)histInterior.elementAt(gr)).intValue()>valorMaxInterior) valorMaxInterior=((Integer)histInterior.elementAt(gr)).intValue();
					}
					// sumar media exterior, para determinar modo, blancos o negros
					if (j<=exi || j>=exf || i<=eyi || i>=eyf) {
						histExterior.setElementAt(new Integer(((Integer)histExterior.elementAt(gr)).intValue()+1),gr);
						mediaExterior+=(gr);
						if (((Integer)histExterior.elementAt(gr)).intValue()>valorMaxExterior) valorMaxExterior=((Integer)histExterior.elementAt(gr)).intValue();
					}
					// buscar valorMax, para luego normalizar
					if (((Integer)hist.elementAt(gr)).intValue()>valorMax) valorMax=((Integer)hist.elementAt(gr)).intValue();
				}
			}
			
			ret="calculo de medias";
			// calculo de medias (y establecer corte por abajo/arriba... busqueda de blancos/negros)
			// calcular medias, ponderando por cantidad de pixeles (histogram)
			media=0;
			mediaExterior=0;
			mediaInterior=0;
			for (i=0;i<255*3;i++) {
				media+=i*((Integer)hist.elementAt(i)).intValue();
				mediaInterior+=i*((Integer)histInterior.elementAt(i)).intValue();
				mediaExterior+=i*((Integer)histExterior.elementAt(i)).intValue();
			}
			media=(float) Math.floor(media/(bits.h*bits.w));
			mediaExterior=(float) Math.floor(mediaExterior / ((bits.h*bits.w)-((exf-exi+1)*(eyf-eyi+1))) );
			mediaInterior=(float) Math.floor(mediaInterior/((cxf-cxi+1)*(cyf-cyi+1)) );
			
			boolean down=false; // para determinar si buscar blancos, o negros
			if (mediaInterior>mediaExterior) down=true; else down=false;
			ret=("medias: "+media+"     int: "+mediaInterior+"     ext: "+mediaExterior+ "    down="+down);
			
			
			ret=("calculo desviacion tipica");
			// calculo desviacion tipica respecto de la zonta central
			float desv=0f;
			float desvExterior=0f;
			float desvInterior=0f;
			for (i=0;i<bits.h;i++) {
				for (j=0;j<bits.w;j++) {
					gr=bits.getPixel(j,i);
					//r = (p & 0xFF0000) >> 16;
					//g = (p & 0x00FF00) >> 8;
					//b = (p & 0x0000FF);
					//gr=r+g+b;
					desv+=Math.abs(gr-media);
					desvExterior+=Math.abs(gr-mediaExterior);
					desvInterior+=Math.abs(gr-mediaInterior);
				}
			}
			desv=(desv/(bits.h*bits.w));
			desvExterior=(desvExterior/(bits.h*bits.w));
			desvInterior=(desvInterior/(bits.h*bits.w));
			
			
			ret=("umbralizar: determinar corte");
			// umbralizar imagen
			float umbral=UMBRAL_DIF; // umbral de corte
			
			//float valor=0f;	// no puedo usar gr, porque es UNSIGNED int
			cxi=bits.w/2; cyi=bits.h/2;	// coordenadas del centro, para atenuacion
			ret=("umbralizar");
			for (i=0;i<bits.h;i++) {
				for (j=0;j<bits.w;j++) {
					gr=bits.getPixel(j,i);
					//r = (p & 0xFF0000) >> 16;
					//g = (p & 0x00FF00) >> 8;
					//b = (p & 0x0000FF);
					//gr=r+g+b;
					int difInt=(int) Math.abs(Math.floor(((gr-mediaInterior))*64));
					int difExt=(int) Math.abs(Math.floor(((gr-mediaExterior))*64));
					if (difInt<(difExt*umbral)) gr=255; else gr=0;
					bits.setPixel(j,i,gr);
				}
			}
			
			ret=("erosion y centroide");
			// erosion, area y centroide
			int area=0;
			float centrox=0f;
			float centroy=0f;
			for (i=0;i<bits.h;i++) {
				for (j=0;j<bits.w;j++) {
					p = bits.getPixel(j,i);
					// erosion
					if (p!=0) { // algo
						if  ( (bits.getPixel(j-1,i)==0 && bits.getPixel(j+1,i)==0) || (bits.getPixel(j,i-1)==0 && bits.getPixel(j,i+1)==0) ) { // rodeado de nada (en H o V)
							p=0; // fondo (negro)
						}
					}
					bits.setPixel(j,i,p);
					if (p!=0) { // AREA y centroide
						centrox+=j;
						centroy+=i;
						area++;
					}
				} // for j
			} // for i
			// centroide
			centrox=(float) Math.floor(centrox/area);
			centroy=(float) Math.floor(centroy/area);
			ret="centrox: "+centrox+" \ncentroy: "+centroy;
			
			ret=("gusano, buscar inicio");
			// contorno (por gusano)
			// busqueda de punto inicial para gusano 
			// desde centroide... en direccion al centro de la imagen
			int gx=(int) centrox;
			int gy=(int) centroy;
			int agx=0,agy=0;
			int gd=2; // 0 arr, 1 der, 2 abj, 3 izq (siempre mod4 %4)
			if (Math.abs(gx-bits.w/2)>Math.abs(gy-bits.h/2)) {
				if (gx>(bits.w/2)) {agx=-1;gd=1;} else {agx=1;gd=3;}
			} else {
				if (gy>(bits.h/2)) {agy=-1;gd=2;} else {agy=1;gd=0;}
			}
			if (bits.getPixel(gx,gy)!=0) { // buscar desde dentro
				while (gx>=0 && gx<bits.w && gy>=0 && gy<bits.h && bits.getPixel(gx,gy)!=0) 
					{gx+=agx; gy+=agy;} // sigo dentro, busco hacia el centro 
				gx-=agx; gy-=agy; // he salido... ultimo pixel bueno conocido, el anterior
			} else { // buscar desde fuera
				gd+=2; // empezar en sentido contrario (que si estabamos ya dentro)
				if (gd>3) gd-=4;
				while (gx>=0 && gx<bits.w && gy>=0 && gy<bits.h && bits.getPixel(gx,gy)==0) 
					{gx+=agx; gy+=agy;} // sigo fuera, busco hacia el centro
				// he entrado... ultimo pixel bueno conocido, el actual
			}
			gd+=gusanoGira(gx,gy,bits,gd);
			// normalizar direccion
			if (gd<0) gd+=4;
			if (gd>3) gd-=4;
			

			ret=("gusano, inicio camino");
			// camino de gusano
			int gix=gx; // guardo valores iniciales para saber cuando he cerrado el circulo
			int giy=gy;
			//int gid=gd;
			Vector camino=new Vector();
			Vector caminoX=new Vector();
			Vector caminoY=new Vector();
			int contorno=0;
			int cmax=(int)(2*Math.PI*Math.sqrt(area/Math.PI)); // contorno maximo (segun area) // contorno de un circulo
			for (contorno=0;contorno<(cmax*4);contorno++) {
				gd+=gusanoGira(gx,gy,bits,gd);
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
				camino.addElement(new Integer(gd));
				caminoX.addElement(new Integer(gx));
				caminoY.addElement(new Integer(gy));
				// pintar camino de gusano
				//im.setPixel(gx,gy,color_contornopixel); // camino en verde
				// comprobar fin del contorno
				if (gx==gix && gy==giy) {// && gd==gid) { // hemos vuelto al inicio
					//im.setPixel(gx,gy,0xffffff); // final el blanco
					//im.setPixel(gx+2,gy,0xffffff); // final el blanco
					break;
				}
			} // for pasos de gusano
			
			// comprobar gusano
			if (camino.size()<5) {
				ret=("ERR: sin camino gusano");
				return ret; //new Boolean(false);
			}
			ret=("camino gusano: "+camino.size());
			

			ret=("suavizar camino");
			// reducir y suavizar el camino 
			Vector suaveX=new Vector();
			Vector suaveY=new Vector();
			int acumX,acumY;
			int step=10;
			int indexSuave;
			for (i=0;i<camino.size()-step+1;i+=step) {
				acumX=acumY=0;
				for (j=0;j<step;j++) {
					indexSuave=i+j;
					if (indexSuave>=camino.size()) indexSuave-=camino.size();
					if (indexSuave<0) indexSuave+=camino.size();
					acumX+=((Integer)caminoX.elementAt(indexSuave)).intValue();
					acumY+=((Integer)caminoY.elementAt(indexSuave)).intValue();
				}
				acumX/=step; acumY/=step;
				suaveX.addElement(new Integer(acumX));
				suaveY.addElement(new Integer(acumY));
			}			
			// comprobar
			if (suaveX.size()<1) {
				ret=("ERR: sin camino suave");
				return ret; //new Boolean(false);
			}
			
			
			ret=("calcular giros");
			// (calcular giros)
			Vector suave=new Vector();
			float ang1,ang2;
			ang2=(float)atan2((((Integer)suaveY.elementAt(1)).intValue()-((Integer)suaveY.elementAt(0)).intValue()),(((Integer)suaveX.elementAt(1)).intValue()-((Integer)suaveX.elementAt(0)).intValue()));
			ang1=(float)atan2((((Integer)suaveY.elementAt(0)).intValue()-((Integer)suaveY.elementAt(suaveX.size()-1)).intValue()),(((Integer)suaveX.elementAt(0)).intValue()-((Integer)suaveX.elementAt(suaveX.size()-1)).intValue()));
			suave.addElement(new Float((ang2-ang1)*180/Math.PI));
			for (i=1;i<suaveX.size()-1;i++) {
				ang1=ang2;
				ang2=(float)atan2((((Integer)suaveY.elementAt(i+1)).intValue()-((Integer)suaveY.elementAt(i)).intValue()),(((Integer)suaveX.elementAt(i+1)).intValue()-((Integer)suaveX.elementAt(i)).intValue()));
				suave.addElement(new Float((ang2-ang1)*180/Math.PI));
			}
			ang1=ang2;
			ang2=(float)atan2((((Integer)suaveY.elementAt(0)).intValue()-((Integer)suaveY.elementAt(suaveX.size()-1)).intValue()),(((Integer)suaveX.elementAt(0)).intValue()-((Integer)suaveX.elementAt(suaveX.size()-1)).intValue()));
			suave.addElement(new Float((ang2-ang1)*180/Math.PI));
			
			// comprobar
			if (suave.size()<1) {
				ret=("ERR: sin angulos del camino suave ");
				return ret; //new Boolean(false);
			}
			
			
			ret=("buscar tramos con giro maximo (y nuevo centroide)");
			// buscar tramos con giro >45 (en absoluto)
			Vector maximos=new Vector();
			Vector maximosPos=new Vector();
			// recalculamos un nuevo centroide
			centrox=0;centroy=0;
			// y un minimo de Y, para luego recortar por el lado contrario (abajo)
			// o un maximo de X, para luego recortar por el lado contrario (izquierda)
			int minY=bits.h;
			int minX=0;
			float acum=0; // giro acumulado en los proximos ZONAGIRO pasos
			for (i=0;i<suave.size();i++) {
				centrox+=((Integer)suaveX.elementAt(i)).intValue();
				centroy+=((Integer)suaveY.elementAt(i)).intValue();
					if (((Integer)suaveY.elementAt(i)).intValue()<minY) {
						minY=((Integer)suaveY.elementAt(i)).intValue();
						minX=((Integer)suaveX.elementAt(i)).intValue();
					}
				// calcular giro acumulado
				acum=0;
				for (j=-ZONAGIRO;j<=ZONAGIRO;j++) {
					v=i+j;
					if (v<0) v+=suave.size();
					if (v>=suave.size()) v-=suave.size();
					acum+=((Float)suave.elementAt(v)).floatValue();
				}
				if (acum>120) {
					//gra.lineStyle(1,color_maximos);
					//gra.drawCircle(suaveX[i],suaveY[i],2);
					maximos.addElement(new Point(((Integer)suaveX.elementAt(i)).intValue(),((Integer)suaveY.elementAt(i)).intValue()));
					maximosPos.addElement(new Integer(i));
				}
			}
			centrox/=suave.size();
			centroy/=suave.size();
			// altura de recorte
			// probar tambien, directamente desde el centro
			// o desplazando el recorte, tambien en X
			centrox+=((centrox-minX)*.5);
			centroy+=((centroy-minY)*.5);
			// comprobar
			if (maximos.size()<1) {
				ret=("ERR: sin maximos (>120º) ");
				return ret; // new Boolean(false);
			}
			
			
			ret=("agrupar maximos cercanos");
			// eliminar puntos cercanos (agrupar)
			Point pc, pn;
			for (i=0;i<maximos.size()-1;i++) {
				pc=((Point)maximos.elementAt(i));
				pn=((Point)maximos.elementAt(i+1));
				if ( Math.abs(((Integer)maximosPos.elementAt(i)).intValue()-((Integer)maximosPos.elementAt(i+1)).intValue())<PASOS_PROXIMOS ) {
					// unificar ambos
					// elimino el primero
					//maximos.splice(i,2,new Point((pc.x+pn.x)/2,(pc.y+pn.y)/2));
					maximos.removeElementAt(i);
					maximos.removeElementAt(i);
					maximos.insertElementAt(new Point((pc.x+pn.x)/2,(pc.y+pn.y)/2), i);
					//maximosPos.splice(i,1); // elimino el 1er indice
					maximosPos.removeElementAt(i);
					i--;
				}
			}
			// comprobacion en la union final-inicio
			pc=((Point)maximos.elementAt(maximos.size()-1));
			pn=((Point)maximos.elementAt(0));
			if ( Math.abs(((Integer)maximosPos.elementAt(maximos.size()-1)).intValue()-(((Integer)maximosPos.elementAt(0)).intValue()+suave.size()))<PASOS_PROXIMOS) {
				// unificar ambos
				// elimino el ultimo, y el primero
				//maximos.splice(maximos.length-1,1);
				maximos.removeElementAt(maximos.size()-1);
				//maximos.splice(0,1,new Point((pc.x+pn.x)/2,(pc.y+pn.y)/2));
				maximos.removeElementAt(0);
				maximos.insertElementAt(new Point((pc.x+pn.x)/2,(pc.y+pn.y)/2), 0);
				// elimino el 1er indice (el ultimo)
				//maximosPos.splice(maximos.length,1); // elimino el 1er indice (el ultimo)
				maximosPos.removeElementAt(maximos.size());
			}
			// comprobar 
			if (maximos.size()<1) {
				ret=("ERR: sin maximos (tras agrupar) ");
				return ret; // new Boolean(false);
			}
			
			
			// quedarnos SOLO con los 5 maximos de interes
			Vector finalesMax=new Vector();
			Vector finalesMaxPos=new Vector();
			ret=("buscar primer maximo (por la izquierda)");
			// buscar el primero (por la izquierda)
			float angInicial=ANGULO_INI;
			int index=-1;
			float angMax=370;
			float ang=0;
			for (i=0;i<maximos.size();i++) {
				pc=((Point)maximos.elementAt(i));
				ang=(float) atan2(pc.y-centroy,pc.x-centrox);
				ang=(float) (ang*180/Math.PI);
				if (ang<0) ang+=360; // todos positivos
				if (ang>angInicial && ang<angMax) {
					angMax=ang;
					index=i;
				}
			}
			// comprobar
			if (index<0) {
				ret=("ERR: sin maximo final ");
				return ret; // new Boolean(false);
			}
			pc=((Point)maximos.elementAt(index));
			finalesMax.addElement(pc);
			finalesMaxPos.addElement(new Integer(((Integer)maximosPos.elementAt(index)).intValue()));
			ret=("maximo: ("+((Integer)maximosPos.elementAt(index))+") "+pc.x+", "+pc.y+"  : "+angMax);

			
			ret=("buscar 4 maximos restantes");
			// seguir buscando los 4 siguientes
			for (i=index+1;(finalesMax.size()<5 && i<maximos.size());i++) {
				pc=((Point)maximos.elementAt(i));
				finalesMax.addElement(new Point(pc));
				finalesMaxPos.addElement( new Integer(((Integer)maximosPos.elementAt(i)).intValue()) );
			}
			ret=("buscar 4 maximos restantes (reinicio del buffer)");
			for (i=0;(finalesMax.size()<5 && i<index);i++) {	// no vale repetir el primero
				pc=((Point)maximos.elementAt(i));
				finalesMax.addElement(new Point(pc));
				finalesMaxPos.addElement( new Integer(((Integer)maximosPos.elementAt(i)).intValue()) );
				if (finalesMax.size()>=5) break;
			}
			/*
			for (i=0;i<finalesMax.size();i++) {
				trace("("+i+") "+((Integer)finalesMaxPos.elementAt(i)));
			}
			//*/
			// comprobar
			if (finalesMax.size()<5) {
				ret=("ERR: sin 5 puntos maximos finales ");
				return ret; //new Boolean(false);
			}
			
			
			ret=("buscando minimos entre los maximos");
			// buscar minimos "entre" los maximos
			Vector finalesMin = new Vector();
			Vector finalesMinPos = new Vector();
			//trace("camino suave: "+suave.length);
			int offset=0; // por si hay que buscar entre el final y el inicio
			for (int dedo=0;dedo<finalesMaxPos.size()-1;dedo++) {
				angMax=0; // buscando angulo minimo
				index=-1; // indice de la posicion del angulo menor buscado
				//trace("dedo "+dedo+" ("+finalesMaxPos[dedo]+"->"+finalesMaxPos[dedo+1]+")");
				offset=0;
				if (((Integer)finalesMaxPos.elementAt(dedo)).intValue()>((Integer)finalesMaxPos.elementAt(dedo+1)).intValue()) offset=suave.size();
				ret="antes de entrar en dedo: "+dedo;
				for (i=((Integer)finalesMaxPos.elementAt(dedo)).intValue();(i-offset)<((Integer)finalesMaxPos.elementAt(dedo+1)).intValue();i++) {
					// calcular giro acumulado
					acum=0;
					for (j=-2;j<3;j++) {
						v=i+j;
						if (v<0) v+=suave.size();
						if (v>=suave.size()) v-=offset;
						acum+=((Float)suave.elementAt(v)).floatValue();
					} 
					//ret=("dedo: "+dedo+"  ("+i+")  "+acum);
					if (acum<angMax) {
						angMax=acum;
						index=i;
						if (index>=suave.size()) index-=offset;
						//ret=ret+"   <---";
					}
				}
				// hueco encontrado en index (con angMax)
				if (index!=-1) {
					ret=("encontrado: dedo "+dedo+" en "+index+" ("+angMax+"º)");
					finalesMinPos.addElement(new Integer(index));
					finalesMin.addElement(new Point(((Integer)suaveX.elementAt(index)).intValue(),((Integer)suaveY.elementAt(index)).intValue()));
					//ret="tras añadir punto";
				}
			}
			// comprobar
			if (finalesMin.size()<4) {
				ret=("ERR: sin 4 puntos minimos finales ");
				return ret; // new Boolean(false);
			}
			
			
			// BUSCAR LAS BASES DE LOS DEDOS
			// usando punta, direccion a centroide
			// interseccion a minimo, direccion perp.
			Vector bases=new Vector();
			Point tP, tB, tDP, tDB;
			float tY, tX;
			for (i=0;i<5;i++) {	// buscar bases de los 5 dedos
				tP=((Point)finalesMax.elementAt(i));	// punta del dedo N
				if (i<3) tB=((Point)finalesMin.elementAt(i)); // base entre dedos N y N+1
				else tB=((Point)finalesMin.elementAt(i-1)); // base entre dedos N-1 y N
				tDP=new Point((int)(centrox-tP.x), (int)(centroy-tP.y)); // direccion desde tP a centroide
				tDB=new Point(tDP.y,-tDP.x); 	// perpendicular a tDP
				tY=(tDB.y*(tDP.x*tP.y-tDP.y*tP.x+tDP.y*tB.x)-tDB.x*tDP.y*tB.y)/(tDP.x*tDB.y-tDB.x*tDP.y);
				tX=(((tY-tP.y)*tDP.x)/tDP.y)+tP.x;
				bases.addElement(new Point(new Float(tX).intValue(),new Float(tY).intValue()));
			}
			
			
			// HACER LOS CALCULOS FINALES
			namespace.area=new Double((100f*area)/(bits.w*bits.h));	// CUIDADO, cuenta todos los pixeles umbralizados (fuera de la mano tambien)
			namespace.contorno=new Double(100f*contorno/cmax);
			namespace.largo0=new Double(Point.distance(((Point)bases.elementAt(0)), ((Point)finalesMax.elementAt(0))));
			namespace.largo1=new Double(Point.distance(((Point)bases.elementAt(1)), ((Point)finalesMax.elementAt(1))));
			namespace.largo2=new Double(Point.distance(((Point)bases.elementAt(2)), ((Point)finalesMax.elementAt(2))));
			namespace.largo3=new Double(Point.distance(((Point)bases.elementAt(3)), ((Point)finalesMax.elementAt(3))));
			namespace.largo4=new Double(Point.distance(((Point)bases.elementAt(4)), ((Point)finalesMax.elementAt(4))));
			namespace.ancho0=new Double(Point.distance(((Point)bases.elementAt(0)), ((Point)finalesMin.elementAt(0)))*2);
			namespace.ancho1=new Double(Point.distance(((Point)bases.elementAt(1)), ((Point)finalesMin.elementAt(1)))*2);
			namespace.ancho2=new Double(Point.distance(((Point)bases.elementAt(2)), ((Point)finalesMin.elementAt(2)))*2);
			namespace.ancho3=new Double(Point.distance(((Point)bases.elementAt(3)), ((Point)finalesMin.elementAt(2)))*2);
			namespace.ancho4=new Double(Point.distance(((Point)bases.elementAt(4)), ((Point)finalesMin.elementAt(3)))*2);
			namespace.anchopalma=new Double(Point.distance(((Point)bases.elementAt(1)), ((Point)bases.elementAt(4))));
			
			/*
		 	// guardar imagen
		 	FileConnection imageFile = null;;
		    byte[] rawData = image.getData();
		    try{
		        //You can change the folder location on the SD card if you want
		        imageFile = (FileConnection) Connector.open(namespace.foto);
		        if(!imageFile.exists()){
		            imageFile.create();
		        }
		        //Write raw data
		        OutputStream outStream = imageFile.openOutputStream();
		        outStream.write(rawData);
		        outStream.close();
		        imageFile.close();
		    } catch(IOException ioe){
		        //handle exception
		    } finally {
		        try{
		            if(imageFile != null){
		                imageFile.close();
		            } 
		        } catch(IOException ioe){
		        }
		    }
		    //*/
		    
			return new Boolean(true);
	 	} // if bits
	 	
	 	
		return ret;
		//return new Boolean(true);
		} catch (Exception e) {
			return new Boolean(false);
			//return new String(ret+"\n"+e.getMessage());
		}
	}
	
	private double atan2(double y, double x) {
        double coeff_1 = Math.PI / 4d;
        double coeff_2 = 3d * coeff_1;
        double abs_y = Math.abs(y)+ 1e-10f;
        double r, angle;
        if (x >= 0d) {
            r = (x - abs_y) / (x + abs_y);
            angle = coeff_1;
        } else {
            r = (x + abs_y) / (abs_y - x);
            angle = coeff_2;
        }
        angle += (0.1963f * r * r - 0.9817f) * r;
        return y < 0.0f ? -angle : angle;
    }

	private int gusanoGira(int gx, int gy, Bits bits, int gd) {
		if (gusanoBusca(gx,gy,bits,gd-1)) { // buscar en izq
			return -1; // giro a izqu
		} else if (gusanoBusca(gx,gy,bits,gd)) {	// else buscar adelante
			return 0; // mantiene la direccion
		} else if (gusanoBusca(gx,gy,bits,gd+1)) { // else buscar derecha
			return 1; // giro a derecha
		} else {	// else volver atras (por donde vino)
			return 2; // media vuelta //180º
		}
	}

	private boolean gusanoBusca(int gx,int gy, Bits im, int d) {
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
		if (gx<0 || gx>=im.w || gy<0 || gy>=im.h) return false;
		return (im.getPixel(gx,gy)!=0);
	}

	public final static class Point {
		public int x=0,y=0;
		public Point(int x,int y) {
			this.x=x;
			this.y=y;
		}
		public Point(Point p) {
			if (p!=null) {
				this.x=p.x;
				this.y=p.y;
			}
		}
		public static float distance(Point i, Point f) {
			return (float) (Math.sqrt((i.x-f.x)*(i.x-f.x))+((i.y-f.y)*(i.y-f.y)));
		}
	}
	
	public final class Bits {
		public int bmpData[];
		public int w=0;
		public int h=0;
		
		public Bits(Bitmap imagen) {
			w=imagen.getWidth();
			h=imagen.getHeight();
			bmpData = new int[w*h];
			
			imagen.getARGB(bmpData, 0, w, 0, 0, w, h);
		}
		
		public int getPixel(int x, int y) {
			if (x<0 || y<0 || x>=w || y>=h) return 0;
			int i=y*w+x;
			//int alpha = bmpData[i] >> 24;
            int red = (bmpData[i] >> 16) & 0xFF;
            int green = (bmpData[i] >> 8) & 0xFF;
            int blue = bmpData[i] & 0xFF;
            
            //int grey = (int) (0.3 * red + 0.59 * green + 0.11 * blue);
            int grey = (int) (0.33 *(red +  green +  blue));
			return grey;
		}
		
		public void setPixel(int x, int y, int grey) {
			if (x<0 || y<0 || x>=w || y>=h || grey<0 || grey>255) return;
			int i=y*w+x;
			int fin = (grey<<24)+(grey<<16)+(grey<<8)+grey;
			bmpData[i]=fin;
		}
	}
}
