import 'package:material_ui/material_ui.dart';
import 'package:test123/const/const.dart';
import 'package:test123/data/covid_content.dart';
import 'package:test123/loginPage/login2.dart';
import 'package:test123/screens/info/info_screen.dart';
import 'package:test123/services/auth_service.dart';
import 'package:test123/services/covid_stats_service.dart';
import 'package:test123/utils/format.dart';

class Home extends StatefulWidget {
  Home({super.key, AuthService? authService, CovidStatsService? statsService})
      : _authService = authService ?? AuthService(),
        _statsService = statsService ?? CovidStatsService();

  final AuthService _authService;
  final CovidStatsService _statsService;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  CovidStats? _stats;
  bool _loadingStats = true;
  String? _statsError;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  @override
  void dispose() {
    widget._statsService.dispose();
    super.dispose();
  }

  Future<void> _loadStats() async {
    setState(() {
      _loadingStats = true;
      _statsError = null;
    });
    try {
      final CovidStats stats = await widget._statsService.fetchWorldwide();
      if (!mounted) return;
      setState(() {
        _stats = stats;
        _loadingStats = false;
      });
    } on CovidStatsException catch (error) {
      if (!mounted) return;
      setState(() {
        _statsError = error.message;
        _loadingStats = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _statsError = 'Could not load worldwide cases. Try again.';
        _loadingStats = false;
      });
    }
  }

  Future<void> _signout() async {
    await widget._authService.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const Login2()),
    );
  }

  Future<void> _showHelplines() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Help-line numbers',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              for (final Helpline helpline in kHelplines)
                ListTile(
                  leading: const Icon(Icons.phone, color: kPrimaryColor),
                  title: Text(helpline.number),
                  subtitle: Text(helpline.label),
                  onTap: () async {
                    final bool opened = await callHelpline(helpline.number);
                    if (!opened && sheetContext.mounted) {
                      ScaffoldMessenger.of(sheetContext).showSnackBar(
                        SnackBar(
                          content: Text(
                              'Could not open the dialer for ${helpline.number}.'),
                        ),
                      );
                    }
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _openXRayInfo() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const InfoScreen(
          title: 'X-Ray Scan',
          icon: Icons.medical_services_outlined,
          paragraphs: [
            'This app cannot scan or read chest X-rays.',
            'A chest X-ray alone cannot confirm or rule out COVID-19. Only a qualified doctor can interpret a scan together with your symptoms and a lab test.',
            'If you have fever, cough or trouble breathing, contact a doctor or a testing centre. Use the helpline numbers below to get advice.',
          ],
        ),
      ),
    );
  }

  void _openPlasmaInfo() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const InfoScreen(
          title: 'Plasma Donation',
          icon: Icons.volunteer_activism_outlined,
          paragraphs: [
            'Plasma from people who recovered from COVID-19 may help some patients. Doctors decide if plasma therapy is suitable.',
            'To donate plasma, you usually need to have fully recovered, be in good health, and meet the age and weight rules of the blood bank.',
            'Contact a nearby blood bank or hospital to check eligibility and book an appointment. This app does not collect donations.',
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    return Scaffold(
      floatingActionButton: SizedBox(
        height: 50,
        width: width * .9,
        child: Material(
          color: kPrimaryColor,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: _showHelplines,
            child: const Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.phone_in_talk, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text(
                    "HELP-LINE NUMBERS",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      backgroundColor: const Color(0xFFEEEEEE),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            width: double.infinity,
            decoration: const BoxDecoration(
              color: kPrimaryColor,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          "COVID 19",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Sign out',
                        onPressed: _signout,
                        icon: const Icon(Icons.logout, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Coronavirus Relief Fund",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "This fund helps stop the virus spread and supports communities on the front lines.",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _HeaderAction(
                          label: 'X-Ray Scan',
                          background: Colors.white,
                          foreground: Colors.black,
                          onTap: _openXRayInfo,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _HeaderAction(
                          label: 'Plasma Donation',
                          background: Colors.redAccent,
                          foreground: Colors.white,
                          onTap: _openPlasmaInfo,
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadStats,
              child: ListView(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        Text(
                          'Symptoms of ',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'COVID 19',
                          style: TextStyle(
                            color: kPrimaryColor,
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 150,
                    width: double.infinity,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: kSymptoms.length,
                      itemBuilder: (context, index) {
                        final Symptom symptom = kSymptoms[index];
                        return Column(
                          children: [
                            Container(
                              margin: const EdgeInsets.all(10),
                              height: 100,
                              width: 100,
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  image: AssetImage(
                                      'assets/images/${symptom.image}'),
                                  fit: BoxFit.none,
                                  scale: 25,
                                ),
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black38,
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              symptom.title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text(
                      'Prevention ',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 116,
                    width: double.infinity,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: kPreventionTips.length,
                      itemBuilder: (context, index) {
                        final PreventionTip tip = kPreventionTips[index];
                        return Container(
                          margin: const EdgeInsets.all(10),
                          padding: const EdgeInsets.all(10),
                          height: 96,
                          width: 165,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black38,
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Image.asset('assets/images/${tip.image}',
                                  scale: 24),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tip.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: kPrimaryColor,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      tip.description,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  _CasesCard(
                    stats: _stats,
                    loading: _loadingStats,
                    error: _statsError,
                    onRetry: _loadStats,
                  ),
                  const SizedBox(height: 90),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: SizedBox(
          height: 50,
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: foreground,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CasesCard extends StatelessWidget {
  const _CasesCard({
    required this.stats,
    required this.loading,
    required this.error,
    required this.onRetry,
  });

  final CovidStats? stats;
  final bool loading;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    String subtitle;
    if (loading) {
      subtitle = 'Loading worldwide cases...';
    } else if (error != null) {
      subtitle = error!;
    } else if (stats != null) {
      subtitle =
          '${formatCount(stats!.cases)} Confirmed  ·  ${formatCount(stats!.recovered)} Recovered  ·  ${formatCount(stats!.deaths)} Deaths';
    } else {
      subtitle = 'No data';
    }

    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(10),
      constraints: const BoxConstraints(minHeight: 80),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset('assets/images/maps.png', scale: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "CASES",
                  style: TextStyle(
                    color: kPrimaryColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Text(
                  "Overview Worldwide (live)",
                  style: TextStyle(
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: error != null ? Colors.red.shade700 : null,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Refresh worldwide cases',
            onPressed: loading ? null : onRetry,
            icon: const Icon(Icons.refresh, color: kPrimaryColor),
          ),
        ],
      ),
    );
  }
}
