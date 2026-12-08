import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

const firebaseOptions = FirebaseOptions(
  apiKey: "AIzaSyAVIsUW4SHlD5GXPiZ89EMkM2ZWJVJKcrM",
  authDomain: "orion-express-5728b.firebaseapp.com",
  projectId: "orion-express-5728b",
  storageBucket: "orion-express-5728b.firebasestorage.app",
  messagingSenderId: "567953995014",
  appId: "1:567953995014:web:b5ed519a541fb5ffadda87",
);

const colorFondo = Color(0xFF0B1437);
const colorNaranja = Color(0xFFFF8A00);
const colorVioleta = Color(0xFF7C4DFF);

const estiloTitulo = TextStyle(
    color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold);
const estiloError = TextStyle(color: Colors.redAccent);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  runApp(const OrionApp());
}

class OrionApp extends StatelessWidget {
  const OrionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Orión Express',
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorFondo,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Orión Express',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Tu ciudad, a un pedido',
                  style: TextStyle(color: Colors.white70, fontSize: 16)),
              const SizedBox(height: 40),
              Wrap(
                spacing: 24,
                runSpacing: 24,
                alignment: WrapAlignment.center,
                children: [
                  OptionCircle(
                    label: 'Soy cliente',
                    icon: Icons.person,
                    color: colorNaranja,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const CustomerLoginScreen()),
                    ),
                  ),
                  OptionCircle(
                    label: 'Registrar negocio',
                    icon: Icons.store,
                    color: colorVioleta,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const BusinessLoginScreen()),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OptionCircle extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const OptionCircle(
      {super.key,
      required this.label,
      required this.icon,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        height: 150,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: Colors.white),
            const SizedBox(height: 8),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

Future<User?> signInWithGoogle() async {
  final cred =
      await FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
  return cred.user;
}

// ---------- CLIENTE ----------

class CustomerLoginScreen extends StatefulWidget {
  const CustomerLoginScreen({super.key});

  @override
  State<CustomerLoginScreen> createState() => _CustomerLoginScreenState();
}

class _CustomerLoginScreenState extends State<CustomerLoginScreen> {
  User? _user = FirebaseAuth.instance.currentUser;
  String? _error;
  bool _loading = false;

  Future<void> _signIn() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = await signInWithGoogle();
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('customers')
            .doc(user.uid)
            .set({
          'name': user.displayName ?? '',
          'email': user.email ?? '',
          'lastLogin': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
      setState(() => _user = user);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    setState(() => _user = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        backgroundColor: colorFondo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _user == null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Bienvenido a Orión Express',
                        textAlign: TextAlign.center, style: estiloTitulo),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _loading ? null : _signIn,
                      icon: const Icon(Icons.login),
                      label: Text(
                          _loading ? 'Entrando...' : 'Continuar con Google'),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Text(_error!,
                          textAlign: TextAlign.center, style: estiloError),
                    ],
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Hola, ${_user!.displayName ?? ''}',
                        textAlign: TextAlign.center, style: estiloTitulo),
                    const SizedBox(height: 8),
                    Text(_user!.email ?? '',
                        style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 24),
                    OutlinedButton(
                      onPressed: _signOut,
                      child: const Text('Cerrar sesión'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

// ---------- NEGOCIO ----------

class BusinessLoginScreen extends StatefulWidget {
  const BusinessLoginScreen({super.key});

  @override
  State<BusinessLoginScreen> createState() => _BusinessLoginScreenState();
}

class _BusinessLoginScreenState extends State<BusinessLoginScreen> {
  User? _user = FirebaseAuth.instance.currentUser;
  DocumentSnapshot<Map<String, dynamic>>? _business;
  bool _checked = false;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (_user != null) _loadBusiness();
  }

  Future<void> _loadBusiness() async {
    final doc = await FirebaseFirestore.instance
        .collection('businesses')
        .doc(_user!.uid)
        .get();
    if (mounted) {
      setState(() {
        _business = doc;
        _checked = true;
      });
    }
  }

  Future<void> _signIn() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = await signInWithGoogle();
      setState(() => _user = user);
      if (user != null) await _loadBusiness();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    setState(() {
      _user = null;
      _business = null;
      _checked = false;
    });
  }

  Widget _content() {
    if (_user == null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Registro de negocio',
              textAlign: TextAlign.center, style: estiloTitulo),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _loading ? null : _signIn,
            icon: const Icon(Icons.login),
            label: Text(_loading ? 'Entrando...' : 'Continuar con Google'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, textAlign: TextAlign.center, style: estiloError),
          ],
        ],
      );
    }
    if (!_checked) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_business != null && _business!.exists) {
      final data = _business!.data()!;
      final pendiente = data['status'] == 'pending';
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(data['businessName'] ?? '',
              textAlign: TextAlign.center, style: estiloTitulo),
          const SizedBox(height: 12),
          Text(
            pendiente
                ? 'Tu negocio está pendiente de validación.'
                : 'Tu negocio está activo.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text('Plan: ${data['plan']} (\$${data['planPrice']} al mes)',
              style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: _signOut,
            child: const Text('Cerrar sesión'),
          ),
        ],
      );
    }
    return BusinessForm(user: _user!, onSaved: _loadBusiness);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        backgroundColor: colorFondo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(child: _content()),
      ),
    );
  }
}

class BusinessForm extends StatefulWidget {
  final User user;
  final VoidCallback onSaved;

  const BusinessForm({super.key, required this.user, required this.onSaved});

  @override
  State<BusinessForm> createState() => _BusinessFormState();
}

class _BusinessFormState extends State<BusinessForm> {
  static const categorias = ['Restaurante', 'Taquería', 'Tienda', 'Farmacia', 'Otro'];
  static const precios = {'basico': 150, 'premium': 350};

  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _direccion = TextEditingController();
  final _telefono = TextEditingController();
  final _ingresos = TextEditingController();
  String _categoria = categorias.first;
  String _plan = 'basico';
  bool _guardando = false;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    _direccion.dispose();
    _telefono.dispose();
    _ingresos.dispose();
    super.dispose();
  }

  InputDecoration _dec(String label) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white38)),
        focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white)),
      );

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      await FirebaseFirestore.instance
          .collection('businesses')
          .doc(widget.user.uid)
          .set({
        'ownerId': widget.user.uid,
        'ownerEmail': widget.user.email ?? '',
        'businessName': _nombre.text.trim(),
        'category': _categoria,
        'address': _direccion.text.trim(),
        'phone': _telefono.text.trim(),
        'estimatedRevenue': int.parse(_ingresos.text.trim()),
        'plan': _plan,
        'planPrice': precios[_plan],
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
      widget.onSaved();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Datos de tu negocio',
                textAlign: TextAlign.center, style: estiloTitulo),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nombre,
              style: const TextStyle(color: Colors.white),
              decoration: _dec('Nombre del negocio'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Escribe el nombre' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _categoria,
              dropdownColor: colorFondo,
              style: const TextStyle(color: Colors.white),
              decoration: _dec('Categoría'),
              items: categorias
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _categoria = v!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _direccion,
              style: const TextStyle(color: Colors.white),
              decoration: _dec('Dirección'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Escribe la dirección' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _telefono,
              keyboardType: TextInputType.phone,
              style: const TextStyle(color: Colors.white),
              decoration: _dec('Teléfono'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Escribe el teléfono' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ingresos,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: _dec('Ingreso mensual estimado (MXN)'),
              validator: (v) => (int.tryParse(v?.trim() ?? '') == null)
                  ? 'Escribe solo números'
                  : null,
            ),
            const SizedBox(height: 24),
            const Text('Elige tu plan',
                style: TextStyle(color: Colors.white, fontSize: 18)),
            RadioListTile<String>(
              value: 'basico',
              groupValue: _plan,
              activeColor: colorNaranja,
              title: const Text('Básico: \$150 al mes',
                  style: TextStyle(color: Colors.white)),
              onChanged: (v) => setState(() => _plan = v!),
            ),
            RadioListTile<String>(
              value: 'premium',
              groupValue: _plan,
              activeColor: colorNaranja,
              title: const Text('Premium: \$350 al mes',
                  style: TextStyle(color: Colors.white)),
              onChanged: (v) => setState(() => _plan = v!),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _guardando ? null : _guardar,
              child: Text(_guardando ? 'Guardando...' : 'Enviar registro'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, textAlign: TextAlign.center, style: estiloError),
            ],
          ],
        ),
      ),
    );
  }
}