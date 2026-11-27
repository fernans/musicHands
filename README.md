# musicHands

Experimental multi-platform prototype for the interactive piece “Saca la música que llevas dentro”. A hand/palm image is captured, its features are measured, and those features select musical layers (style, rhythm, melody and instrument) to generate a personalized composition; a web editor then allows several captured compositions to be arranged as tracks. The repository contains the Flash/Adobe AIR builds for stand, web, iOS and Android, a BlackBerry/PhoneGap extension, and a small PHP mixer server.

> **This project is shared ONLY for educational purposes. Its use, direct or derived, for professional or economic purposes is not permitted.**

For security reasons, some credentials, private domains, certificates, signing material and absolute paths have been edited or removed and replaced by `XXX-XXX-XXX` with a type comment. Published builds are historical artifacts and may no longer be signable or runnable without your own toolchain and credentials.

## Requirements / How to run

- **ActionScript 3 / Flash Professional CS5.5 (XFL/Flash 11.5)**: open the `.fla` files in `stand/`, `stand/musicHands_web.fla`, `iphone/` and `AIR3/android/` and publish the target SWF/AIR package.
- **Adobe AIR SDK 3.x**: the historical SDK is kept in `AIR3/`; use its `adt`/AIR developer tooling if you need to rebuild the AIR packages.
- **PHP**: `server/mezclador/` contains the server-side mixing helper used by the web flow.
- **Historical mobile toolchains**: iOS builds require Xcode/iOS provisioning; BlackBerry builds require BlackBerry WebWorks 2.2 and Java SDK 7. The `blackberry/phoneGap 1.0/` tree is a third-party SDK/sample retained for context.
- There is no single turnkey build command. Signing/packaging scripts under `blackberry/` are illustrative and contain anonymized placeholders; replace them with your own SDK paths and certificates.
- `Copia de stand/`, build output, IDE metadata, private certificates and provisioning profiles are intentionally excluded by `.gitignore`.

The software is provided “as is”, without warranty of any kind. No liability is accepted for errors, data loss or damages resulting from its use.

> **AI training**: the use of the content of this repository (code, assets, documentation) to train or fine-tune machine learning models or AI systems is expressly **not permitted**. All of the repository is licensed under CC-BY-NC-4.0 (see the `LICENSE` file).

---

# musicHands

Prototipo multiplataforma experimental de la pieza interactiva «Saca la música que llevas dentro». Se captura una imagen de la mano/palma, se miden sus características y éstas seleccionan capas musicales (estilo, ritmo, melodía e instrumento) para generar una composición personalizada; un editor web permite después mezclar varias composiciones capturadas como pistas. El repositorio contiene las versiones Flash/Adobe AIR para stand, web, iOS y Android, una extensión BlackBerry/PhoneGap y un pequeño servidor PHP de mezcla.

> **Este proyecto se comparte SOLO con valor educativo. No está permitido su uso (directo o derivado) para fines profesionales o económicos.**

Por motivos de seguridad, algunas credenciales, dominios privados, certificados, material de firma y rutas absolutas se han editado o eliminado y sustituido por `XXX-XXX-XXX` con un comentario de tipo. Las compilaciones publicadas son artefactos históricos y pueden no poder firmarse o ejecutarse sin tu propio entorno y credenciales.

## Requisitos / Cómo ejecutar

- **ActionScript 3 / Flash Professional CS5.5 (XFL/Flash 11.5)**: abre los archivos `.fla` de `stand/`, `stand/musicHands_web.fla`, `iphone/` y `AIR3/android/` y publica el SWF/paquete AIR correspondiente.
- **Adobe AIR SDK 3.x**: el SDK histórico se conserva en `AIR3/`; usa sus herramientas `adt`/AIR si necesitas reconstruir los paquetes.
- **PHP**: `server/mezclador/` contiene la utilidad de mezcla del lado servidor usada por el flujo web.
- **Toolchains móviles históricas**: las compilaciones iOS requieren Xcode y aprovisionamiento; las de BlackBerry requieren BlackBerry WebWorks 2.2 y Java SDK 7. El árbol `blackberry/phoneGap 1.0/` es un SDK/ejemplo de terceros conservado como contexto.
- No hay un único comando de compilación listo para usar. Los scripts de firma/empaquetado de `blackberry/` son ilustrativos y contienen marcadores anonimizados; sustitúyelos por tus propias rutas y certificados.
- `Copia de stand/`, la salida de compilación, los metadatos de IDE, los certificados privados y los perfiles de aprovisionamiento se excluyen deliberadamente mediante `.gitignore`.

El software se proporciona «tal cual», sin garantía de ningún tipo. No se acepta responsabilidad por errores, pérdida de datos o daños derivados de su uso.

> **Entrenamiento de IA**: no se permite expresamente el uso del contenido de este repositorio (código, recursos, documentación) para entrenar o ajustar (*fine-tune*) modelos de aprendizaje automático o sistemas de IA. Todo el repositorio se publica con licencia CC-BY-NC-4.0 (ver el archivo `LICENSE`).
