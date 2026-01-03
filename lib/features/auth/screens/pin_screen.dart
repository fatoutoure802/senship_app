import 'package:flutter/material.dart';
import '../services/auth_api.dart';

class PinScreen extends StatefulWidget {
  const PinScreen({super.key});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pinController = TextEditingController();
  final _authApi = AuthApi();

  bool _isLoading = false;
  bool _obscureText = true;

  String? _phone;
  String? _mode;

  // 🔐 LOGIQUE CONFIRMATION
  String? _firstPin;
  bool _isConfirmStep = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    _phone ??= args['phone'];
    _mode ??= args['mode']; // 'create' | 'login'
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final pin = _pinController.text.trim();
    final isCreateMode = _mode == 'create';

    /// 🔐 ÉTAPE 1 : SAISIE PIN (LOCAL UNIQUEMENT)
    if (isCreateMode && !_isConfirmStep) {
      _firstPin = pin;
      _isConfirmStep = true;
      _pinController.clear();
      setState(() {});
      return; // ⛔ PAS DE BACKEND
    }

    /// 🔐 ÉTAPE 2 : CONFIRMATION PIN
    if (isCreateMode && pin != _firstPin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Les codes PIN ne correspondent pas'),
          backgroundColor: Colors.red,
        ),
      );
      _firstPin = null;
      _isConfirmStep = false;
      _pinController.clear();
      setState(() {});
      return; // ⛔ PAS DE BACKEND
    }

    /// ✅ APPEL BACKEND (UNE SEULE FOIS)
    setState(() => _isLoading = true);

    final response = isCreateMode
        ? await _authApi.createPin(_phone!, pin)
        : await _authApi.loginPin(_phone!, pin);

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (response['success'] == true) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message'] ?? 'Erreur'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCreateMode = _mode == 'create';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isCreateMode
              ? (_isConfirmStep ? 'Confirmer le PIN' : 'Créer un PIN')
              : 'Connexion',
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.lock,
                  size: 80,
                  color: Colors.blue,
                ),
                const SizedBox(height: 32),
                Text(
                  isCreateMode
                      ? (_isConfirmStep
                          ? 'Confirmez votre code PIN'
                          : 'Créez votre code PIN')
                      : 'Entrez votre code PIN',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 48),
                TextFormField(
                  controller: _pinController,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: _obscureText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    letterSpacing: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    hintText: '••••',
                    counterText: '',
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureText
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureText = !_obscureText;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'PIN requis';
                    }
                    if (value.length != 4) {
                      return 'PIN à 4 chiffres';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        )
                      : Text(
                          isCreateMode
                              ? (_isConfirmStep
                                  ? 'Confirmer'
                                  : 'Continuer')
                              : 'Se connecter',
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
