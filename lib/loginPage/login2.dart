import 'package:material_ui/material_ui.dart';
import 'package:test123/const/const.dart';
import 'package:test123/screens/homepage/home.dart';
import 'package:test123/services/auth_service.dart';
import 'package:test123/utils/validators.dart';

import 'widgets/login_button.dart';

class Login2 extends StatefulWidget {
  const Login2({super.key, this.authService});

  /// Optional injection point for tests. Defaults to the Firebase-backed service.
  final AuthService? authService;

  @override
  State<Login2> createState() => _Login2State();
}

class _Login2State extends State<Login2> {
  bool _showLogin = true;
  bool _isLoading = false;
  bool _obscurePassword = true;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  late final AuthService _authService = widget.authService ?? AuthService();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _showLogin = !_showLogin;
      _confirmPasswordController.clear();
    });
    _formKey.currentState?.reset();
  }

  Future<void> _submit() async {
    if (_isLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
    });

    try {
      if (_showLogin) {
        await _authService.signIn(
          email: _emailController.text,
          password: _passwordController.text,
        );
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Home()),
        );
      } else {
        await _authService.register(
          email: _emailController.text,
          password: _passwordController.text,
        );
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
        await _showDialog(
          'Account created for ${_emailController.text.trim()}. You can now log in.',
        );
        if (!mounted) return;
        setState(() {
          _showLogin = true;
          _confirmPasswordController.clear();
          _passwordController.clear();
        });
        _formKey.currentState?.reset();
      }
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      await _showDialog(error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      await _showDialog('Something went wrong. Try again.');
    }
  }

  Future<void> _showDialog(String message) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Alert'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(message),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Ok'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final height = size.height;
    final width = size.width;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            constraints: BoxConstraints.expand(height: height * .65),
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/loginBG.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(
            constraints: const BoxConstraints.expand(),
            decoration: const BoxDecoration(
              color: Colors.black38,
            ),
          ),
          Positioned(
            bottom: 0,
            top: height * .40,
            child: ClipPath(
              clipper: CusClipper(),
              child: Container(
                height: height * .6,
                width: width,
                decoration: const BoxDecoration(
                  color: Color(0xffeeeeee),
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  const Text(
                    "Welcome",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _showLogin
                        ? "Login to your account"
                        : "Sign up to your account",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(
                        Radius.circular(20),
                      ),
                    ),
                    child: Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 5),
                          TextFormField(
                            key: const Key('emailField'),
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            validator: validateEmail,
                            decoration: const InputDecoration(
                              hintText: "Email",
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                          ),
                          const SizedBox(height: 15),
                          TextFormField(
                            key: const Key('passwordField'),
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            textInputAction: _showLogin
                                ? TextInputAction.done
                                : TextInputAction.next,
                            autofillHints: [
                              _showLogin
                                  ? AutofillHints.password
                                  : AutofillHints.newPassword
                            ],
                            validator: validatePassword,
                            onFieldSubmitted:
                                _showLogin ? (_) => _submit() : null,
                            decoration: InputDecoration(
                              hintText: "Password",
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Show password'
                                    : 'Hide password',
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                          ),
                          if (!_showLogin) ...[
                            const SizedBox(height: 15),
                            TextFormField(
                              key: const Key('confirmPasswordField'),
                              controller: _confirmPasswordController,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.newPassword],
                              validator: (value) => validateConfirmPassword(
                                  value, _passwordController.text),
                              onFieldSubmitted: (_) => _submit(),
                              decoration: const InputDecoration(
                                hintText: "Confirm Password",
                                prefixIcon: Icon(Icons.lock_outline),
                              ),
                            ),
                          ],
                          const SizedBox(height: 25),
                          LoginButton(
                            name: _showLogin ? "Login" : 'Signup',
                            isLoading: _isLoading,
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _showLogin
                            ? "Create account? "
                            : "Already have an Account?",
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                      TextButton(
                        onPressed: _isLoading ? null : _toggleMode,
                        child: Text(
                          _showLogin ? "Sign up" : "Login",
                          style: const TextStyle(
                            color: kPrimaryColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CusClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final height = size.height;
    final width = size.width;

    Path clippedPath = Path();

    clippedPath.moveTo(0, height * .4);
    clippedPath.lineTo(0, height);
    clippedPath.lineTo(width, height);
    clippedPath.lineTo(width, 0);
    clippedPath.lineTo(0, height * .4);

    return clippedPath;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return false;
  }
}
