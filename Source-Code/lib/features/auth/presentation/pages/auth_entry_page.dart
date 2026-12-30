import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/shelfloop_logo.dart';
import '../../../shelf/domain/usecases/get_marketplace_listings.dart';
import '../../../shelf/presentation/pages/shelf_page.dart';
import 'admin_dashboard_page.dart';
import 'registration_page.dart';

enum AccountRole { student, admin }

class _DemoAccount {
  const _DemoAccount({
    required this.role,
    required this.name,
    required this.email,
    required this.password,
  });

  final AccountRole role;
  final String name;
  final String email;
  final String password;
}

class AuthEntryPage extends StatelessWidget {
  const AuthEntryPage({required this.getMarketplaceListings, super.key});

  final GetMarketplaceListings getMarketplaceListings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: ShelfLoopLogo(size: 66)),
                  const SizedBox(height: 22),
                  Text(
                    'Welcome to ShelfLoop',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose how you would like to sign in.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 28),
                  _RoleCard(
                    icon: Icons.school_rounded,
                    title: 'Student & community',
                    subtitle: 'Reuse uniforms, exchange books, and donate.',
                    color: theme.colorScheme.secondary,
                    onTap: () => _openLogin(context, AccountRole.student),
                  ),
                  const SizedBox(height: 14),
                  _RoleCard(
                    icon: Icons.admin_panel_settings_rounded,
                    title: 'Administrator',
                    subtitle: 'Sign in to manage your ShelfLoop community.',
                    color: theme.colorScheme.primary,
                    onTap: () => _openLogin(context, AccountRole.admin),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => _openRegistration(context),
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text('Create a community account'),
                  ),
                  const SizedBox(height: 20),
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => ShelfPage(
                          getMarketplaceListings: getMarketplaceListings,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: const Text('Explore the sample shelf'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openLogin(BuildContext context, AccountRole role) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoleLoginPage(
          role: role,
          getMarketplaceListings: getMarketplaceListings,
        ),
      ),
    );
  }

  void _openRegistration(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const RegistrationPage()));
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_ios_rounded, size: 16, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class RoleLoginPage extends StatefulWidget {
  const RoleLoginPage({
    required this.role,
    required this.getMarketplaceListings,
    super.key,
  });

  final AccountRole role;
  final GetMarketplaceListings getMarketplaceListings;

  @override
  State<RoleLoginPage> createState() => _RoleLoginPageState();
}

class _RoleLoginPageState extends State<RoleLoginPage> {
  static const _demoAccounts = [
    _DemoAccount(
      role: AccountRole.admin,
      name: 'ShelfLoop Admin',
      email: 'admin@shelfloop.com',
      password: 'Admin@123',
    ),
    _DemoAccount(
      role: AccountRole.student,
      name: 'Hariharesh',
      email: 'hariharesh@shelfloop.com',
      password: 'User@123',
    ),
    _DemoAccount(
      role: AccountRole.student,
      name: 'Arun',
      email: 'arun@shelfloop.com',
      password: 'User@123',
    ),
    _DemoAccount(
      role: AccountRole.student,
      name: 'Priya',
      email: 'priya@shelfloop.com',
      password: 'User@123',
    ),
  ];

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late AccountRole _selectedRole = widget.role;
  bool _passwordVisible = false;
  bool _submitted = false;
  String? _loginError;

  bool get _isAdmin => _selectedRole == AccountRole.admin;
  String get _roleName => _isAdmin ? 'Admin' : 'Normal User';
  Color _roleColor(BuildContext context) => _isAdmin
      ? Theme.of(context).colorScheme.primary
      : Theme.of(context).colorScheme.secondary;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final roleColor = _roleColor(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to account types',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                autovalidateMode: _submitted
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(child: ShelfLoopLogo(size: 66)),
                    const SizedBox(height: 22),
                    Text(
                      _isAdmin ? 'Admin sign in' : 'User sign in',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isAdmin
                          ? 'Manage listings, requests, and community activity.'
                          : 'Sign in to keep good things in circulation.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Sign in as',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      children: [
                        ChoiceChip(
                          key: const ValueKey('login-role-normal-user'),
                          avatar: const Icon(Icons.person_outline_rounded),
                          label: const Text('Normal User'),
                          selected: !_isAdmin,
                          onSelected: (_) => _selectRole(AccountRole.student),
                        ),
                        ChoiceChip(
                          key: const ValueKey('login-role-admin'),
                          avatar: const Icon(
                            Icons.admin_panel_settings_outlined,
                          ),
                          label: const Text('Admin'),
                          selected: _isAdmin,
                          onSelected: (_) => _selectRole(AccountRole.admin),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'Email address',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const ValueKey('login-email'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        hintText: 'you@example.com',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: _validateEmail,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Password',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const ValueKey('login-password'),
                      controller: _passwordController,
                      obscureText: !_passwordVisible,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onFieldSubmitted: (_) => _signIn(),
                      decoration: InputDecoration(
                        hintText: 'Enter your password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          tooltip: _passwordVisible
                              ? 'Hide password'
                              : 'Show password',
                          onPressed: () => setState(() {
                            _passwordVisible = !_passwordVisible;
                          }),
                          icon: Icon(
                            _passwordVisible
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ),
                      validator: _validatePassword,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _showResetMessage,
                        child: const Text('Forgot password?'),
                      ),
                    ),
                    if (_loginError != null) ...[
                      const SizedBox(height: 4),
                      Container(
                        key: const ValueKey('login-credentials-error'),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              color: theme.colorScheme.onErrorContainer,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _loginError!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onErrorContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 54,
                      child: FilledButton(
                        onPressed: _signIn,
                        style: FilledButton.styleFrom(
                          backgroundColor: roleColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text('Sign in'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildDemoAccounts(theme),
                    if (!_isAdmin) ...[
                      const SizedBox(height: 14),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'New to ShelfLoop?',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          TextButton(
                            onPressed: _openRegistration,
                            child: const Text('Create account'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Please enter your email address.';
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailPattern.hasMatch(email)) {
      return 'That email doesn’t look quite right. Check it and try again.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Please enter your password.';
    if (password.length < 8) {
      return 'Use at least 8 characters for your password.';
    }
    return null;
  }

  Widget _buildDemoAccounts(ThemeData theme) {
    final accounts = _demoAccounts
        .where((account) => account.role == _selectedRole)
        .toList();

    return Container(
      key: const ValueKey('demo-accounts-section'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Demo Accounts',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Frontend demonstration only. Choose an account to autofill.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          for (final account in accounts)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          account.name,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          account.email,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                        Text(
                          'Password: ${account.password}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    key: ValueKey(
                      'use-demo-account-${_demoAccountSlug(account)}',
                    ),
                    onPressed: () => _fillDemoAccount(account),
                    child: const Text('Use account'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _demoAccountSlug(_DemoAccount account) =>
      account.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');

  void _selectRole(AccountRole role) {
    if (_selectedRole == role) return;
    setState(() {
      _selectedRole = role;
      _emailController.clear();
      _passwordController.clear();
      _submitted = false;
      _loginError = null;
    });
  }

  void _fillDemoAccount(_DemoAccount account) {
    setState(() {
      _selectedRole = account.role;
      _emailController.text = account.email;
      _passwordController.text = account.password;
      _submitted = false;
      _loginError = null;
    });
  }

  void _signIn() {
    setState(() {
      _submitted = true;
      _loginError = null;
    });
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;
    _DemoAccount? matchingAccount;
    for (final account in _demoAccounts) {
      if (account.role == _selectedRole &&
          account.email == email &&
          account.password == password) {
        matchingAccount = account;
        break;
      }
    }

    if (matchingAccount == null) {
      setState(() {
        _loginError =
            'Those credentials do not match a demo ${_roleName.toLowerCase()} account.';
      });
      return;
    }

    FocusScope.of(context).unfocus();
    if (matchingAccount.role == AccountRole.admin) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => AdminDashboardPage(
            getMarketplaceListings: widget.getMarketplaceListings,
          ),
        ),
      );
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            ShelfPage(getMarketplaceListings: widget.getMarketplaceListings),
      ),
    );
  }

  void _showResetMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Password recovery is not available for local demo accounts.',
        ),
      ),
    );
  }

  void _openRegistration() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const RegistrationPage()));
  }
}
