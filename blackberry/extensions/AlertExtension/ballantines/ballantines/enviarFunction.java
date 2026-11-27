package ballantines;

import java.io.IOException;
import java.io.InputStream;

import net.rim.device.api.script.ScriptableFunction;
import javax.microedition.io.Connector;
import javax.microedition.io.HttpConnection;

public class enviarFunction extends ScriptableFunction {
	private ballantinesNamespace namespace;
	
	public enviarFunction(ballantinesNamespace namespac) {
		this.namespace = namespac;
	}
	
	public int toFixed3(Double v) {
		return (new Double(Math.floor(v.doubleValue()*1000))).intValue();
	}
	
	public Object invoke(Object obj, Object[] args) throws Exception
	{
		String url="http://XXX-XXX-XXX/planb/mezclaPistas.php"; // private domain
		url+="?p_estilo="+(namespace.estilo.intValue()-1);
		url+="&p_area="+toFixed3(namespace.area);
		url+="&p_contorno="+toFixed3(namespace.contorno);
		url+="&p_palma="+toFixed3(namespace.anchopalma);
		url+="&p_l0="+toFixed3(namespace.largo0);
		url+="&p_a0="+toFixed3(namespace.ancho0);
		url+="&p_l1="+toFixed3(namespace.largo1);
		url+="&p_a1="+toFixed3(namespace.ancho1);
		url+="&p_l2="+toFixed3(namespace.largo2);
		url+="&p_a2="+toFixed3(namespace.ancho2);
		url+="&p_l3="+toFixed3(namespace.largo3);
		url+="&p_a3="+toFixed3(namespace.ancho3);
		url+="&p_l4="+toFixed3(namespace.largo4);
		url+="&p_a4="+toFixed3(namespace.ancho4);
		
		url+=";deviceside=true;interface=wifi";
		// XXX-XXX-XXX — private domain
			
		// comunicar con el servidor
		try {
			InputStream is = null;
	        int rc; 
			HttpConnection fconn = (HttpConnection)Connector.open(url);
			rc = fconn.getResponseCode();
            if (rc != HttpConnection.HTTP_OK) {
                return new Boolean(false);
            }
            is = fconn.openInputStream();
            int len = (int)fconn.getLength();
            
            namespace.codigo=(new Integer(len).toString());
            byte[] data;
            if (len > 0) {
                int actual = 0;
                int bytesread = 0 ;
                data = new byte[len];
                while ((bytesread != len) && (actual != -1)) {
                   actual = is.read(data, bytesread, len - bytesread);
                   bytesread += actual;
                }
            } else {
                int ch;
                String temp=new String();
                while ((ch = is.read()) != -1) {
                  temp+=((char)ch);
                }
                data=temp.getBytes();
            }
            
            is.close();
			// leer codigo devuelto
            namespace.codigo=new String(data);
			fconn.close();
		}
	 	catch (IOException ioe) {
	 		namespace.codigo=new String("excp: "+url);
	 		return new Boolean(false);
	 	}
	 	
	 	return new String(url);
		//return new Boolean(true);
	}
	
}
