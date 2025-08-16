import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'models/product.dart';
import 'models/user.dart';
import 'models/order.dart';
import 'services/hive_service.dart';
import 'services/product_service.dart';
import 'services/auth_service.dart';
import 'services/order_service.dart';
import 'repositories/user_repository.dart';
import 'repositories/order_repository.dart';
import 'pages/login_page.dart';
import 'services/session_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WeShop Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const StartupPage(),
      localizationsDelegates: [],
      supportedLocales: const [Locale('en'), Locale('sw')],
    );
  }
}

class StartupPage extends StatefulWidget {
  const StartupPage({super.key});

  @override
  State<StartupPage> createState() => _StartupPageState();
}

class _StartupPageState extends State<StartupPage> {
  late Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = HiveService.init();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return const HomePage();
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ProductService _productService = ProductService();
  final AuthService _auth = AuthService();
  final OrderService _orderService = OrderService();
  final UserRepository _userRepo = UserRepository();
  final OrderRepository _orderRepo = OrderRepository();
  final SessionService _session = SessionService();
  final _uuid = const Uuid();

  bool _showNav = false; // start with nav hidden
  int _index = 0; // products view selected

  String _tr(String en, String sw) {
    final locale = Localizations.localeOf(context).languageCode;
    return locale == 'sw' ? sw : en;
  }

  @override
  Widget build(BuildContext context) {
    Widget bodyWidget;
    switch (_index) {
      case 1:
        bodyWidget = _ordersPage();
        break;
      case 2:
        bodyWidget = _chatsPlaceholder();
        break;
      case 3:
        bodyWidget = _accountPage();
        break;
      default:
        bodyWidget = _productsPage();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_tr('WeShop Demo Home', 'Nyumbani WeShop')),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: bodyWidget,
      bottomNavigationBar: _showNav
          ? NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.store),
                  label: 'Products',
                ),
                NavigationDestination(
                  icon: Icon(Icons.list_alt),
                  label: 'Orders',
                ),
                NavigationDestination(icon: Icon(Icons.chat), label: 'Chats'),
                NavigationDestination(
                  icon: Icon(Icons.person),
                  label: 'Account',
                ),
              ],
            )
          : null,
    );
  }

  Widget _productsPage() {
    final products = _productService.listAll();
    final currentUserId = _session.currentUserId;
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          if (currentUserId == null)
            Container(
              color: Colors.yellow[50],
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _tr('Login to buy or sell', 'Ingia ili kununua au kuuza'),
                  ),
                  ElevatedButton(
                    onPressed: _navigateToLogin,
                    child: Text(_tr('Login', 'Ingia')),
                  ),
                ],
              ),
            ),
          Expanded(
            child: products.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.storefront,
                          size: 72,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _tr(
                            'No products yet. Tap the play button to add demo data.',
                            'Hakuna bidhaa. Bonyeza kitufe kucheza kuongeza data ya onyesho.',
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: products.length,
                    itemBuilder: (context, idx) {
                      final p = products[idx];
                      return Card(
                        child: ListTile(
                          isThreeLine: true,
                          title: Text(p.name),
                          subtitle: Text(p.description),
                          trailing: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('\$${p.price.toStringAsFixed(2)}'),
                              const SizedBox(height: 8),
                              ElevatedButton(
                                onPressed: currentUserId == null
                                    ? null
                                    : () => _onBuyProduct(p),
                                child: Text(_tr('Buy', 'Nunua')),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: _addDemoData,
                  child: Text(_tr('Add demo data', 'Ongeza data ya onyesho')),
                ),
                ElevatedButton(
                  onPressed: () async {
                    // toggle nav if logged in
                    if (_session.currentUserId == null) {
                      await _navigateToLogin();
                      return;
                    }
                    setState(() => _showNav = !_showNav);
                  },
                  child: Text(
                    _showNav
                        ? _tr('Hide menu', 'Ficha menyu')
                        : _tr('Show menu', 'Onyesha menyu'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onBuyProduct(Product p) async {
    final currentUserId = _session.currentUserId;
    if (currentUserId == null) return;

    final buyer = _userRepo.getById(currentUserId);
    if (buyer == null) return;

    int qty = 1;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateDialog) {
            return AlertDialog(
              title: Text(_tr('Buy ${p.name}', 'Nunua ${p.name}')),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Text('Quantity:'),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () =>
                            setStateDialog(() => qty = (qty > 1 ? qty - 1 : 1)),
                        icon: const Icon(Icons.remove),
                      ),
                      Text('$qty'),
                      IconButton(
                        onPressed: () => setStateDialog(() => qty = (qty + 1)),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(_tr('Cancel', 'Ghairi')),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final order = Order(
                      id: _uuid.v4(),
                      buyerId: buyer.id,
                      sellerId: p.sellerId,
                      productId: p.id,
                      quantity: qty,
                      totalPrice: p.price * qty,
                      status: 'pending',
                      paymentStatus: 'paid',
                      createdAt: DateTime.now(),
                    );
                    final ok = await _orderService.placeOrder(order);
                    Navigator.of(ctx).pop();
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          ok
                              ? _tr('Order placed', 'Oda imewekwa')
                              : _tr(
                                  'Failed to place order (maybe insufficient stock)',
                                  'Imeshindwa kuweka oda (labda hisa haina)',
                                ),
                        ),
                      ),
                    );
                  },
                  child: Text(_tr('Confirm', 'Thibitisha')),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _ordersPage() {
    final orders = _orderRepo.getAll();
    if (orders.isEmpty)
      return Center(child: Text(_tr('No orders yet', 'Hakuna maagizo')));
    return ListView.builder(
      itemCount: orders.length,
      itemBuilder: (context, idx) {
        final o = orders[idx];
        return Card(
          child: ListTile(
            title: Text('${_tr('Order', 'Oda')} ${o.id} - ${o.status}'),
            subtitle: Text(
              '${_tr('Product', 'Bidhaa')}: ${o.productId}\n${_tr('Qty', 'Kiasi')}: ${o.quantity}\n${_tr('Total', 'Jumla')}: \$${o.totalPrice.toStringAsFixed(2)}',
            ),
            trailing: o.status != 'completed'
                ? ElevatedButton(
                    onPressed: () async {
                      await _orderService.completeOrder(o.id);
                      setState(() {});
                    },
                    child: Text(_tr('Complete', 'Kamilisha')),
                  )
                : Text(_tr('Done', 'Imekamilika')),
          ),
        );
      },
    );
  }

  Widget _chatsPlaceholder() {
    return const Center(child: Text('Chats (not implemented yet)'));
  }

  Widget _accountPage() {
    final uid = _session.currentUserId;
    final user = uid == null ? null : _userRepo.getById(uid);
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (user == null) ...[
            Text(_tr('Not logged in', 'Hujalogwi')),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _navigateToLogin,
              child: Text(_tr('Register / Login', 'Jisajili / Ingia')),
            ),
          ] else ...[
            Text(
              '${_tr('Logged in as', 'Imeingia kama')}: ${user.name} (${user.role})',
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () async {
                await _session.clear();
                setState(() {});
              },
              child: Text(_tr('Logout', 'Toka')),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _navigateToLogin() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
    setState(() {});
  }

  Future<void> _addDemoData() async {
    // create demo admin, seller, buyer and a product
    final now = DateTime.now();
    final admin = User(
      id: 'admin',
      name: 'Administrator',
      email: 'admin@local',
      phone: '000',
      role: 'admin',
      status: 'active',
      createdAt: now,
      balance: 0.0,
    );

    final seller = User(
      id: 'seller1',
      name: 'Demo Seller',
      email: 'seller@local',
      phone: '111',
      role: 'seller',
      status: 'active',
      createdAt: now,
    );

    final buyer = User(
      id: 'buyer1',
      name: 'Demo Buyer',
      email: 'buyer@local',
      phone: '222',
      role: 'buyer',
      status: 'active',
      createdAt: now,
    );

    final product = Product(
      id: 'p-demo-1',
      sellerId: seller.id,
      name: 'Demo Phone',
      description: 'Demo product for testing',
      price: 99.99,
      stock: 5,
      images: const [],
      status: 'active',
      createdAt: now,
    );

    await _auth.addDirectUser(admin);
    await _auth.addDirectUser(seller);
    await _auth.addDirectUser(buyer);
    await _productService.add(product);

    setState(() {});
  }
}
