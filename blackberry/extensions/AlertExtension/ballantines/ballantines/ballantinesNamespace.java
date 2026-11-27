package ballantines;

import net.rim.device.api.script.Scriptable;

public final class ballantinesNamespace extends Scriptable {
	public static final String FIELD_ESTILO = "estilo";
	public static final String FIELD_FOTO = "foto";
	public static final String FIELD_CODIGO = "codigo";
	public static final String FUNCT_ANALIZAR = "analizar";
	public static final String FUNCT_ENVIAR = "enviar";
	
	public Integer estilo= new Integer(0);
	public String foto = new String("undefined");
	public Double largo0 = new Double(0);
	public Double largo1 = new Double(0);
	public Double largo2 = new Double(0);
	public Double largo3 = new Double(0);
	public Double largo4 = new Double(0);
	public Double ancho0 = new Double(0);
	public Double ancho1 = new Double(0);
	public Double ancho2 = new Double(0);
	public Double ancho3 = new Double(0);
	public Double ancho4 = new Double(0);
	public Double anchopalma = new Double(0);
	public Double contorno=new Double(0);
	public Double area=new Double(0);
	public String codigo=new String("no vale");
	
	public analizarFunction callAnalizar;
	public enviarFunction callEnviar;

	
	public ballantinesNamespace() {
		this.callAnalizar = new analizarFunction(this);
		this.callEnviar = new enviarFunction(this);
	}
	
	// The getField() function is called when the
	//  dot '.' extender is used on your JavaScript object.
	public Object getField(String name) throws Exception {
		if (name.equals(FIELD_ESTILO)) {
			return this.estilo;
		} else if (name.equals(FIELD_FOTO)) {
			return this.foto;
		} else if (name.equals(FIELD_CODIGO)) {
			return this.codigo;
		} else if (name.equals(FUNCT_ANALIZAR)) {
			return this.callAnalizar;
		} else if (name.equals(FUNCT_ENVIAR)) {
			return this.callEnviar;
		}
		return super.getField(name);
	}
	
	public boolean putField(String name, Object value) throws Exception {
		if (name.equals(FIELD_ESTILO)) {
			this.estilo=((Integer)value);
			return true;
		} else if (name.equals(FIELD_FOTO)) {
			this.foto=((String)value);
			return true;
		}
		return false;
	}
}
