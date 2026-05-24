package com.example.artesanias_andinas

// CAMBIO CRÍTICO (Lab 18): FlutterFragmentActivity en lugar de FlutterActivity.
// FlutterActivity no soporta FragmentManager, que es requerido por local_auth >=2.0
// para mostrar el diálogo nativo de BiometricPrompt (huella/Face ID).
// Si se mantiene FlutterActivity se obtiene:
//   PlatformException(error, Fragment... not attached to activity)
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity()
