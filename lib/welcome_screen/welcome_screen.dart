import 'package:material_ui/material_ui.dart';
import 'package:test123/const/const.dart';
import 'package:test123/loginPage/login2.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  static const List<String> _images = [
    'assets/images/person.png',
    'assets/images/001.jpeg',
    'assets/images/2.png',
  ];
  static const List<String> _titles = [
    'page 1',
    'The threat is the virus, not the people',
    'Be Informed\nBe Prepared\nBe Smart\nBe Safe'
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _changeIndex(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _next() {
    if (_currentIndex == _titles.length - 1) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => const Login2()));
    } else {
      _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut);
    }
  }

  void _previous() {
    _pageController.previousPage(
        duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    final bool isLastPage = _currentIndex == _titles.length - 1;
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  kPrimaryColor,
                  kSecondaryColor,
                ],
              ),
            ),
            constraints: const BoxConstraints.expand(),
            child: SafeArea(
              child: PageView.builder(
                onPageChanged: _changeIndex,
                controller: _pageController,
                itemCount: _titles.length,
                itemBuilder: (BuildContext context, int index) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 80),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 260,
                          margin: const EdgeInsets.only(top: 40),
                          padding: const EdgeInsets.all(40.0),
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(_images[index]),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                        Text(
                          _titles[index],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            bottom: 15,
            left: 15,
            right: 15,
            child: SafeArea(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentIndex >= 1)
                    TextButton.icon(
                      onPressed: _previous,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.arrow_back_ios),
                      label: const Text(
                        "Previous",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else
                    const SizedBox(),
                  TextButton(
                    onPressed: _next,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isLastPage ? "Login" : "Next",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(isLastPage
                            ? Icons.login
                            : Icons.arrow_forward_ios),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
