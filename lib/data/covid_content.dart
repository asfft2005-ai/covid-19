/// Static reference content shown on the home screen.
class Symptom {
  const Symptom({required this.title, required this.image});

  final String title;
  final String image;
}

class PreventionTip {
  const PreventionTip({
    required this.title,
    required this.description,
    required this.image,
  });

  final String title;
  final String description;
  final String image;
}

class Helpline {
  const Helpline({required this.number, required this.label});

  final String number;
  final String label;
}

const List<Symptom> kSymptoms = [
  Symptom(title: 'Fever', image: '1.png'),
  Symptom(title: 'Dry Cough', image: '2.png'),
  Symptom(title: 'Headache', image: '3.png'),
  Symptom(title: 'Chest Pain', image: '4.png'),
];

const List<PreventionTip> kPreventionTips = [
  PreventionTip(
    title: 'Wash hands',
    description: 'Clean hands often with soap and water.',
    image: 'a1.png',
  ),
  PreventionTip(
    title: 'Wear a mask',
    description: 'Cover your nose and mouth in public places.',
    image: 'a2.png',
  ),
  PreventionTip(
    title: 'Cover coughs',
    description: 'Use a tissue or your bent elbow.',
    image: 'a3.png',
  ),
  PreventionTip(
    title: 'Keep distance',
    description: 'Stay away from crowded places.',
    image: 'a4.png',
  ),
];

const List<Helpline> kHelplines = [
  Helpline(number: '1075', label: 'National health helpline (India)'),
  Helpline(number: '102', label: 'Ambulance (India)'),
  Helpline(number: '108', label: 'Emergency response (India)'),
];
