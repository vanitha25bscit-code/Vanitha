import 'package:flutter/foundation.dart';

/// A guided offline English writing task with key details and a model answer.
@immutable
class WritingExercise {
  const WritingExercise({
    required this.id,
    required this.title,
    required this.category,
    required this.level,
    required this.scenario,
    required this.instruction,
    required this.minWords,
    required this.keyPhrases,
    required this.sampleAnswer,
    required this.tips,
  });

  final String id;
  final String title;
  final String category;
  final String level;
  final String scenario;
  final String instruction;
  final int minWords;
  final List<String> keyPhrases;
  final String sampleAnswer;
  final List<String> tips;
}

const List<WritingExercise> writingExercises = [
  WritingExercise(
    id: 'writing_voicemail',
    title: 'Leave a Voicemail',
    category: 'Telephone',
    level: 'Beginner',
    scenario:
        'You called the college placement office, but no one answered. Leave a clear, polite voicemail.',
    instruction:
        'Write 3-5 sentences. Say who you are, why you called, and how they can reach you.',
    minWords: 28,
    keyPhrases: ['hello', 'calling', 'please', 'thank'],
    sampleAnswer:
        'Hello, this is Priya Nair calling from the placement office. I am calling to confirm my interview appointment for Monday. Please call me back at 98765 43210. Thank you for your time.',
    tips: [
      'Start with a greeting and your full name.',
      'Say your phone number slowly and clearly.',
      'End with a polite thank you.',
    ],
  ),
  WritingExercise(
    id: 'writing_reschedule',
    title: 'Reschedule a Meeting',
    category: 'Workplace',
    level: 'Beginner',
    scenario:
        'You cannot attend tomorrow\'s team meeting at 10:00 AM. Write a polite message to your manager to reschedule.',
    instruction:
        'Write 3-4 sentences. Apologize, suggest a new time, and confirm when you are available.',
    minWords: 30,
    keyPhrases: ['sorry', 'reschedule', 'available', 'thank'],
    sampleAnswer:
        'Dear Sir, I am sorry that I cannot attend the team meeting tomorrow at 10:00 AM. Could we reschedule it to Thursday afternoon? I am available after 2:00 PM. Thank you for understanding.',
    tips: [
      'Apologize briefly at the start.',
      'Suggest a specific new day or time.',
      'Thank the reader for their understanding.',
    ],
  ),
  WritingExercise(
    id: 'writing_interview_intro',
    title: 'Introduce Yourself in an Interview',
    category: 'Interview',
    level: 'Intermediate',
    scenario:
        'A hiring manager says, "Tell me about yourself." Write a short professional introduction.',
    instruction:
        'Write 3-4 sentences about your name, current studies or work, one strength, and why you are interested.',
    minWords: 35,
    keyPhrases: ['my name', 'student', 'experience', 'interested'],
    sampleAnswer:
        'Good morning. My name is Priya Nair, and I am a final-year computer science student. I have experience building mobile applications and working in team projects. I am interested in this role because I enjoy solving real problems with technology.',
    tips: [
      'Mention your name and current role first.',
      'Share one relevant skill or experience.',
      'Explain why you are interested in the role.',
    ],
  ),
  WritingExercise(
    id: 'writing_product_enquiry',
    title: 'Ask About a Product',
    category: 'Shopping',
    level: 'Beginner',
    scenario:
        'You want to buy a jacket online, but you need more details before ordering. Write a polite enquiry to the shop.',
    instruction:
        'Write 3-4 sentences asking about the price, available sizes, and return policy.',
    minWords: 30,
    keyPhrases: ['price', 'size', 'return', 'please'],
    sampleAnswer:
        'Hello, I am interested in the blue jacket on your website. Could you please tell me the price and available sizes? I would also like to know about your return policy. Thank you.',
    tips: [
      'Use "Could you please..." to sound polite.',
      'Ask one clear question for each detail you need.',
      'Close with a short thank you.',
    ],
  ),
  WritingExercise(
    id: 'writing_running_late',
    title: 'Tell a Friend You Are Late',
    category: 'Daily Life',
    level: 'Beginner',
    scenario:
        'You are stuck in traffic and will be 10 minutes late to meet your friend at a cafe. Write a short, polite message.',
    instruction:
        'Write 2-3 sentences. Say sorry, explain the delay, and mention when you will arrive.',
    minWords: 20,
    keyPhrases: ['sorry', 'late', 'minutes', 'see you'],
    sampleAnswer:
        'Hi Ravi, I am sorry but I will be about 10 minutes late. I am stuck in traffic near the market. See you at the cafe soon!',
    tips: [
      'Say sorry right away.',
      'Give a simple reason for the delay.',
      'End with a friendly plan to meet.',
    ],
  ),
  WritingExercise(
    id: 'writing_thank_you',
    title: 'Thank-You Email After an Interview',
    category: 'Workplace',
    level: 'Intermediate',
    scenario:
        'You just finished a job interview. Write a short thank-you email to the interviewer.',
    instruction:
        'Write 3-4 sentences thanking the interviewer, mentioning something helpful, and closing politely.',
    minWords: 30,
    keyPhrases: ['thank', 'interview', 'helpful', 'regards'],
    sampleAnswer:
        'Dear Ms. Sharma, Thank you for taking the time to speak with me today. I enjoyed our interview and found your advice very helpful. I look forward to hearing from you. Best regards, Priya Nair.',
    tips: [
      'Start with a clear thank you.',
      'Mention one helpful moment from the interview.',
      'End with "Best regards" and your name.',
    ],
  ),
];

WritingExercise writingExerciseById(String id) {
  for (final exercise in writingExercises) {
    if (exercise.id == id) return exercise;
  }
  return writingExercises.first;
}
