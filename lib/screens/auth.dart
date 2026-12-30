import 'package:flutter/material.dart';
import '../data.dart';
import '../widgets.dart';
import 'dashboard.dart';

class LoginScreen extends StatefulWidget {
  final AppData data;
  const LoginScreen({super.key, required this.data});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  bool hidePassword = true;

  // Validate form fields, then check the local, simulated accounts.
  void login() {
    if (!formKey.currentState!.validate()) return;
    final user = widget.data.login(email.text, password.text);
    if (user == null) {
      showMessage(context, 'Incorrect email or password.');
      return;
    }
    password.clear();
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => DashboardScreen(data: widget.data, user: user),
    ));
  }

  Future<void> register() async {
    final registeredEmail = await Navigator.push<String>(
        context, MaterialPageRoute(
          builder: (_) => RegistrationScreen(data: widget.data),
        ));
    if (registeredEmail != null && mounted) {
      email.text = registeredEmail;
      password.clear();
      showMessage(context, 'Registration successful. Please sign in.');
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: TechBackground(
          child: ScreenBody(
            maxWidth: 460,
            child: Column(
              children: [
                const SizedBox(height: 24),
                const Brand(light: true),
                const SizedBox(height: 22),
                Panel(
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Login', style: TextStyle(
                          fontSize: 25, fontWeight: FontWeight.bold, color: navy)),
                        const SizedBox(height: 5),
                        const Text('Sign in to manage software subscriptions.'),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email address', prefixIcon: Icon(Icons.email_outlined)),
                          validator: validateEmail,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: password,
                          obscureText: hidePassword,
                          decoration: InputDecoration(
                            labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              tooltip: hidePassword ? 'Show password' : 'Hide password',
                              icon: Icon(hidePassword ? Icons.visibility_outlined : Icons.visibility_off),
                              onPressed: () => setState(() => hidePassword = !hidePassword),
                            ),
                          ),
                          validator: (value) => (value ?? '').isEmpty ? 'Enter your password.' : null,
                          onFieldSubmitted: (_) => login(),
                        ),
                        const SizedBox(height: 20),
                        PrimaryButton(label: 'Login', icon: Icons.login, onPressed: login),
                        const SizedBox(height: 6),
                        Center(child: TextButton(
                          onPressed: register, child: const Text('Register as staff'))),
                        const Divider(),
                        const Text('Demo accounts', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        const Text('Administrator  •  Admin123\nadmin@baseerah.example',
                          style: TextStyle(fontSize: 12)),
                        const SizedBox(height: 5),
                        const Text('Staff user  •  Staff123\nstaff@baseerah.example',
                          style: TextStyle(fontSize: 12)),
                        const SizedBox(height: 10),
                        Wrap(spacing: 8, runSpacing: 4, children: [
                          TextButton.icon(
                            onPressed: () {
                              email.text = 'admin@baseerah.example';
                              password.text = 'Admin123';
                            },
                            icon: const Icon(Icons.admin_panel_settings_outlined),
                            label: const Text('Use admin'),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              email.text = 'staff@baseerah.example';
                              password.text = 'Staff123';
                            },
                            icon: const Icon(Icons.person_outline),
                            label: const Text('Use staff'),
                          ),
                        ]),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Demonstration accounts only • No real authentication',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
        ),
      );
}

class RegistrationScreen extends StatefulWidget {
  final AppData data;
  const RegistrationScreen({super.key, required this.data});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();

  // New registrations are assigned the staff role for this session.
  void register() {
    if (!formKey.currentState!.validate()) return;
    widget.data.register(name.text, email.text, password.text);
    Navigator.pop(context, email.text.trim());
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: baseerahHeader('Registration'),
        body: TechBackground(
          child: ScreenBody(
            maxWidth: 460,
            child: Panel(
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Create staff account', style: TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold, color: navy)),
                    const SizedBox(height: 6),
                    const Text('Use example details only. New accounts last for this app session.'),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: name,
                      decoration: const InputDecoration(labelText: 'Full name',
                          prefixIcon: Icon(Icons.person_outline)),
                      validator: (value) => (value ?? '').trim().isEmpty ? 'Enter your name.' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email address',
                          prefixIcon: Icon(Icons.email_outlined)),
                      validator: (value) {
                        final error = validateEmail(value);
                        if (error != null) return error;
                        if (widget.data.emailExists(value!)) return 'Email already registered.';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: password,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Password',
                          prefixIcon: Icon(Icons.lock_outline)),
                      validator: (value) => (value ?? '').length < 6 ? 'Use at least 6 characters.' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: confirm,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Confirm password',
                          prefixIcon: Icon(Icons.lock_outline)),
                      validator: (value) => value != password.text || (value ?? '').isEmpty
                          ? 'Passwords do not match.' : null,
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(label: 'Register', icon: Icons.person_add_alt_1, onPressed: register),
                    Center(child: TextButton(onPressed: () => Navigator.pop(context),
                      child: const Text('Back to login'))),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
