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

const correoAdmin = 'alterrox700@gmail.com';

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

bool _esAdmin(User? user) => user?.email == correoAdmin;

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
                    ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const BusinessListScreen()),
                      ),
                      child: const Text('Ver negocios'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const MyOrdersScreen()),
                      ),
                      child: const Text('Mis pedidos'),
                    ),
                    const SizedBox(height: 12),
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

// ---------- LISTA, MENÚ Y CARRITO PARA CLIENTES ----------

class BusinessListScreen extends StatelessWidget {
  const BusinessListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        backgroundColor: colorFondo,
        foregroundColor: Colors.white,
        title: const Text('Negocios cerca de ti'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('businesses')
            .where('status', isEqualTo: 'active')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Error: ${snapshot.error}',
                      textAlign: TextAlign.center, style: estiloError),
                ));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(
              child: Text('Todavía no hay negocios activos.',
                  style: TextStyle(color: Colors.white70)),
            );
          }
          return ListView(
            children: [
              for (final doc in docs)
                ListTile(
                  textColor: Colors.white,
                  iconColor: colorNaranja,
                  leading: const Icon(Icons.storefront),
                  title: Text(doc.data()['businessName'] ?? ''),
                  subtitle: Text(doc.data()['category'] ?? '',
                      style: const TextStyle(color: Colors.white70)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BusinessMenuScreen(
                        businessId: doc.id,
                        businessName: doc.data()['businessName'] ?? '',
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class BusinessMenuScreen extends StatefulWidget {
  final String businessId;
  final String businessName;

  const BusinessMenuScreen(
      {super.key, required this.businessId, required this.businessName});

  @override
  State<BusinessMenuScreen> createState() => _BusinessMenuScreenState();
}

class _BusinessMenuScreenState extends State<BusinessMenuScreen> {
  final Map<String, Map<String, dynamic>> _carrito = {};
  final _direccion = TextEditingController();
  String? _error;
  bool _enviando = false;

  @override
  void dispose() {
    _direccion.dispose();
    super.dispose();
  }

  int get _subtotal => _carrito.values.fold<int>(
      0,
      (suma, item) =>
          suma + (item['precio'] as int) * (item['cantidad'] as int));

  void _agregar(String id, String nombre, int precio) {
    setState(() {
      final item = _carrito[id];
      if (item == null) {
        _carrito[id] = {'nombre': nombre, 'precio': precio, 'cantidad': 1};
      } else {
        item['cantidad'] = (item['cantidad'] as int) + 1;
      }
    });
  }

  void _quitar(String id) {
    setState(() {
      final item = _carrito[id];
      if (item == null) return;
      final cantidad = (item['cantidad'] as int) - 1;
      if (cantidad <= 0) {
        _carrito.remove(id);
      } else {
        item['cantidad'] = cantidad;
      }
    });
  }

  Future<void> _confirmarPedido() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _error = 'Inicia sesión como cliente primero');
      return;
    }
    final direccion = _direccion.text.trim();
    if (direccion.isEmpty) {
      setState(() => _error =
          'Escribe la dirección de entrega (ej. "casa de mi tía Juanita, portón verde")');
      return;
    }
    setState(() {
      _enviando = true;
      _error = null;
    });
    try {
      await FirebaseFirestore.instance.collection('orders').add({
        'customerId': user.uid,
        'customerName': user.displayName ?? '',
        'businessId': widget.businessId,
        'businessName': widget.businessName,
        'deliveryAddress': direccion,
        'items': [
          for (final e in _carrito.entries)
            {
              'productId': e.key,
              'name': e.value['nombre'],
              'price': e.value['precio'],
              'quantity': e.value['cantidad'],
            }
        ],
        'subtotal': _subtotal,
        'deliveryFee': null,
        'total': null,
        'paymentMethod': 'efectivo',
        'paymentStatus': 'pending',
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
      setState(() {
        _carrito.clear();
        _direccion.clear();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Pedido enviado. Paga en efectivo al recibir.')));
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        backgroundColor: colorFondo,
        foregroundColor: Colors.white,
        title: Text(widget.businessName),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('products')
                  .where('businessId', isEqualTo: widget.businessId)
                  .where('available', isEqualTo: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                      child:
                          Text('Error: ${snapshot.error}', style: estiloError));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Center(
                    child: Text('Este negocio aún no tiene productos.',
                        style: TextStyle(color: Colors.white70)),
                  );
                }
                return ListView(
                  children: [
                    for (final doc in docs)
                      ListTile(
                        textColor: Colors.white,
                        title: Text(doc.data()['name'] ?? ''),
                        subtitle: Text('\$${doc.data()['price']} MXN',
                            style: const TextStyle(color: colorNaranja)),
                        trailing: IconButton(
                          icon: const Icon(Icons.add_circle,
                              color: colorNaranja),
                          onPressed: () => _agregar(
                            doc.id,
                            doc.data()['name'] ?? '',
                            (doc.data()['price'] as num).toInt(),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF13204A),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_carrito.isEmpty)
                    const Text('Tu carrito está vacío',
                        style: TextStyle(color: Colors.white70))
                  else ...[
                    for (final e in _carrito.entries)
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${e.value['cantidad']} x ${e.value['nombre']}',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline,
                                color: Colors.white70),
                            onPressed: () => _quitar(e.key),
                          ),
                        ],
                      ),
                    const SizedBox(height: 8),
                    Text('Subtotal: \$$_subtotal MXN',
                        style: estiloTitulo.copyWith(fontSize: 18)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _direccion,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Dirección de entrega',
                        hintText: 'Ej. casa de mi tía Juanita, portón verde',
                        labelStyle: TextStyle(color: Colors.white70),
                        hintStyle: TextStyle(color: Colors.white38),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Pago: efectivo al recibir',
                        style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _enviando ? null : _confirmarPedido,
                      child: Text(_enviando
                          ? 'Enviando...'
                          : 'Confirmar pedido (sin envío aún)'),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!, style: estiloError),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        backgroundColor: colorFondo,
        foregroundColor: Colors.white,
        title: const Text('Mis pedidos'),
      ),
      body: user == null
          ? const Center(
              child: Text('Inicia sesión primero',
                  style: TextStyle(color: Colors.white70)))
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('orders')
                  .where('customerId', isEqualTo: user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                      child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('Error: ${snapshot.error}',
                        textAlign: TextAlign.center, style: estiloError),
                  ));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Center(
                    child: Text('Aún no tienes pedidos.',
                        style: TextStyle(color: Colors.white70)),
                  );
                }
                return ListView(
                  children: [
                    for (final doc in docs)
                      ListTile(
                        textColor: Colors.white,
                        title: Text(doc.data()['businessName'] ?? ''),
                        subtitle: Text(
                          _textoEstado(doc.data()),
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ),
                  ],
                );
              },
            ),
    );
  }
}

String _textoEstado(Map<String, dynamic> pedido) {
  final pago = pedido['paymentStatus'] == 'paid'
      ? 'Pagado en efectivo'
      : 'Pago en efectivo al recibir';
  switch (pedido['status']) {
    case 'pending':
      return 'Esperando confirmación del negocio';
    case 'accepted':
      return 'Aceptado. Envío: \$${pedido['deliveryFee']}, total: \$${pedido['total']} MXN. $pago';
    case 'rejected':
      return 'Rechazado por el negocio';
    default:
      return pedido['status'] ?? '';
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
          if (!pendiente) ...[
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductsScreen(
                    businessId: _user!.uid,
                    businessName: data['businessName'] ?? '',
                  ),
                ),
              ),
              child: const Text('Administrar menú'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BusinessOrdersScreen(
                    businessId: _user!.uid,
                  ),
                ),
              ),
              child: const Text('Ver pedidos'),
            ),
          ],
          const SizedBox(height: 12),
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
        child: Center(child: SingleChildScrollView(child: _content())),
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
    return Form(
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
    );
  }
}

// ---------- ADMINISTRAR MENÚ (DUEÑO) ----------

class ProductsScreen extends StatefulWidget {
  final String businessId;
  final String businessName;

  const ProductsScreen(
      {super.key, required this.businessId, required this.businessName});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _nombre = TextEditingController();
  final _precio = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    _precio.dispose();
    super.dispose();
  }

  Future<void> _agregar() async {
    final precio = int.tryParse(_precio.text.trim());
    if (_nombre.text.trim().isEmpty || precio == null) {
      setState(() => _error = 'Escribe nombre y precio en números');
      return;
    }
    try {
      await FirebaseFirestore.instance.collection('products').add({
        'businessId': widget.businessId,
        'name': _nombre.text.trim(),
        'price': precio,
        'available': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _nombre.clear();
      _precio.clear();
      setState(() => _error = null);
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  Future<void> _cambiarDisponible(String id, bool valor) async {
    await FirebaseFirestore.instance
        .collection('products')
        .doc(id)
        .update({'available': valor});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        backgroundColor: colorFondo,
        foregroundColor: Colors.white,
        title: Text('Menú: ${widget.businessName}'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _nombre,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Nombre del producto',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),
                TextField(
                  controller: _precio,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Precio (MXN)',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _agregar,
                  child: const Text('Agregar producto'),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: estiloError),
                ],
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('products')
                  .where('businessId', isEqualTo: widget.businessId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs;
                return ListView(
                  children: [
                    for (final doc in docs)
                      SwitchListTile(
                        activeColor: colorNaranja,
                        title: Text(doc.data()['name'] ?? '',
                            style: const TextStyle(color: Colors.white)),
                        subtitle: Text('\$${doc.data()['price']} MXN',
                            style: const TextStyle(color: Colors.white70)),
                        value: doc.data()['available'] == true,
                        onChanged: (v) => _cambiarDisponible(doc.id, v),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- BANDEJA DE PEDIDOS (NEGOCIO) ----------

class BusinessOrdersScreen extends StatelessWidget {
  final String businessId;

  const BusinessOrdersScreen({super.key, required this.businessId});

  Future<void> _aceptar(BuildContext context, String orderId) async {
    final controller = TextEditingController();
    final envio = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colorFondo,
        title: const Text('Costo de envío (MXN)',
            style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(ctx, int.tryParse(controller.text.trim())),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (envio == null) return;

    final ref = FirebaseFirestore.instance.collection('orders').doc(orderId);
    final snap = await ref.get();
    final subtotal = (snap.data()?['subtotal'] as num?)?.toInt() ?? 0;
    await ref.update({
      'status': 'accepted',
      'deliveryFee': envio,
      'total': subtotal + envio,
    });
  }

  Future<void> _rechazar(String orderId) async {
    await FirebaseFirestore.instance
        .collection('orders')
        .doc(orderId)
        .update({'status': 'rejected'});
  }

  Future<void> _marcarCobrado(String orderId) async {
    await FirebaseFirestore.instance
        .collection('orders')
        .doc(orderId)
        .update({'paymentStatus': 'paid'});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        backgroundColor: colorFondo,
        foregroundColor: Colors.white,
        title: const Text('Pedidos'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        // Filtramos por estado en Dart para no necesitar índices compuestos.
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('businessId', isEqualTo: businessId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
                child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Error: ${snapshot.error}',
                  textAlign: TextAlign.center, style: estiloError),
            ));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final pendientes = snapshot.data!.docs
              .where((d) => d.data()['status'] == 'pending')
              .toList();
          final aceptados = snapshot.data!.docs
              .where((d) => d.data()['status'] == 'accepted' &&
                  d.data()['paymentStatus'] != 'paid')
              .toList();

          if (pendientes.isEmpty && aceptados.isEmpty) {
            return const Center(
              child: Text('No hay pedidos por atender.',
                  style: TextStyle(color: Colors.white70)),
            );
          }
          return ListView(
            children: [
              for (final doc in pendientes)
                Card(
                  color: const Color(0xFF13204A),
                  margin: const EdgeInsets.all(8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(doc.data()['customerName'] ?? 'Cliente',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                        Text(
                            'Entregar en: ${doc.data()['deliveryAddress'] ?? 'Sin dirección'}',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 15)),
                        const SizedBox(height: 4),
                        for (final item in (doc.data()['items'] as List? ?? []))
                          Text(
                              '${item['quantity']} x ${item['name']} (\$${item['price']})',
                              style: const TextStyle(color: Colors.white70)),
                        const SizedBox(height: 4),
                        Text('Subtotal: \$${doc.data()['subtotal']} MXN',
                            style: const TextStyle(color: colorNaranja)),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => _rechazar(doc.id),
                              child: const Text('Rechazar',
                                  style: TextStyle(color: Colors.redAccent)),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () => _aceptar(context, doc.id),
                              child: const Text('Aceptar'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              for (final doc in aceptados)
                Card(
                  color: const Color(0xFF13204A),
                  margin: const EdgeInsets.all(8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(doc.data()['customerName'] ?? 'Cliente',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                        Text(
                            'Entregar en: ${doc.data()['deliveryAddress'] ?? 'Sin dirección'}',
                            style: const TextStyle(color: Colors.white70)),
                        Text(
                            'Total a cobrar en efectivo: \$${doc.data()['total']} MXN',
                            style: const TextStyle(color: colorNaranja)),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            onPressed: () => _marcarCobrado(doc.id),
                            child: const Text('Cobrado en efectivo'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}