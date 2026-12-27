import 'package:flutter/foundation.dart';

/// Metadata describing an interactive AI conversation practice scenario.
@immutable
class AiScenario {
  const AiScenario({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.categoryKey,
    required this.difficulty,
    required this.roleLabel,
    required this.openingLine,
    required this.openingTip,
    required this.starterReplies,
    required this.followUpBank,
  });

  final String id;
  final String title;
  final String subtitle;
  final String categoryKey;
  final String difficulty;
  final String roleLabel;
  final String openingLine;
  final String openingTip;
  final List<String> starterReplies;
  final List<(String reply, String tip)> followUpBank;
}

@immutable
class AiReplyResult {
  const AiReplyResult({
    required this.reply,
    required this.coachingTip,
  });

  final String reply;
  final String coachingTip;
}

/// On-device conversational response engine supporting free Voice Conversation
/// and 6 structured English practice scenarios.
///
/// Transparency note: This engine runs 100% locally with zero API keys.
/// Connecting a live cloud LLM (e.g., Gemini or OpenAI) requires configuring
/// an external API endpoint and key.
abstract final class ConversationAiService {
  static const String freeVoiceScenarioId = 'voice_free';

  static const List<AiScenario> scenarios = [
    AiScenario(
      id: 'job_interview',
      title: 'Job Interview',
      subtitle: 'Introduce yourself, explain strengths, and answer politely.',
      categoryKey: 'interview',
      difficulty: 'Intermediate',
      roleLabel: 'Interviewer',
      openingLine:
          'Good morning! Thank you for joining us today. Could you start by telling me a little about yourself and your background?',
      openingTip:
          'Keep your introduction concise: degree/role, one key strength, and why you want this position.',
      starterReplies: [
        'I am a final-year computer science student passionate about mobile apps.',
        'Thank you for having me. I enjoy solving problems and working in teams.',
        'I recently completed a project building an English learning app.',
      ],
      followUpBank: [
        (
          'That sounds impressive! What would you say is your strongest technical or communication skill?',
          'Support your skill with one short real-life example.'
        ),
        (
          'Great answer. Can you share a challenge you faced on a project and how you handled it?',
          'Use the Problem → Action → Result structure.'
        ),
        (
          'I appreciate the clarity. Where do you see yourself growing over the next two years?',
          'Connect your personal growth to skills the team values.'
        ),
        (
          'Thank you for sharing that. Do you have any questions for me about the role or our team?',
          'Asking one thoughtful question shows genuine interest.'
        ),
      ],
    ),
    AiScenario(
      id: 'office_conversation',
      title: 'Office Conversation',
      subtitle: 'Discuss deadlines, collaborate, and give crisp status updates.',
      categoryKey: 'office',
      difficulty: 'Intermediate',
      roleLabel: 'Team Lead',
      openingLine:
          'Hi! Do you have a quick minute to talk about the weekly presentation update?',
      openingTip:
          'Acknowledge availability clearly and mention your current progress right away.',
      starterReplies: [
        'Sure, I have finished the first draft and I am reviewing the slides.',
        'Yes, of course. Would you like me to walk through the key points?',
        'Good morning! I am waiting for one chart before finalizing it.',
      ],
      followUpBank: [
        (
          'Thanks for the update. Is there anything currently blocking your progress that I can help unblock?',
          'State blockers directly without blaming teammates.'
        ),
        (
          'That makes sense. Do you think we can review the final version by Thursday afternoon?',
          'Give a realistic time commitment or suggest a backup time.'
        ),
        (
          'Sounds like a solid plan. Could you send a short summary email to the group after this?',
          'Confirm the agreed next step and deadline before closing.'
        ),
        (
          'Appreciate how organized you are on this. Thanks for the update!',
          'Close warmly and offer help if anything else comes up.'
        ),
      ],
    ),
    AiScenario(
      id: 'telephone_conversation',
      title: 'Telephone Conversation',
      subtitle: 'Greet, confirm details, take messages, and close professionally.',
      categoryKey: 'telephone',
      difficulty: 'Beginner',
      roleLabel: 'Caller',
      openingLine:
          'Hello, good afternoon! May I speak with the coordinator regarding my appointment tomorrow?',
      openingTip:
          'State your name, acknowledge the request, and ask a clarifying question politely.',
      starterReplies: [
        'Good afternoon, you are speaking with the desk. May I have your name?',
        'Of course. Let me check the schedule for you right away.',
        'Could you please share your reference number so I can assist you?',
      ],
      followUpBank: [
        (
          'Yes, my name is Arun and my appointment is scheduled for 11:00 AM. Could we move it to Friday?',
          'Check options calmly and offer two specific times.'
        ),
        (
          'Would Friday at 2:00 PM still be available? I would really appreciate it.',
          'Repeat the date and time once clearly to avoid confusion.'
        ),
        (
          'Perfect, thank you so much! Will I receive a confirmation message?',
          'State clearly what happens next and ask if anything else is needed.'
        ),
        (
          'That is everything I needed. Thank you for your help, goodbye!',
          'End the phone call politely with a warm farewell.'
        ),
      ],
    ),
    AiScenario(
      id: 'shopping_conversation',
      title: 'Shopping Conversation',
      subtitle: 'Ask about sizes, prices, discounts, and return policies.',
      categoryKey: 'shopping',
      difficulty: 'Beginner',
      roleLabel: 'Store Assistant',
      openingLine:
          'Welcome in! Are you looking for something specific today, or just browsing?',
      openingTip:
          'Use "I am looking for..." or "Could you show me..." for polite requests.',
      starterReplies: [
        'Hi! I am looking for a formal shirt for an upcoming interview.',
        'Could you tell me where I can find wireless headphones?',
        'I am just browsing for now, thank you.',
      ],
      followUpBank: [
        (
          'We have a great selection right over here! What size, color, or budget do you prefer?',
          'Give clear preferences to narrow down choices easily.'
        ),
        (
          'This option is currently twenty percent off and comes with a one-year warranty. Would you like to try it?',
          'Ask about fit, return policy, or payment options politely.'
        ),
        (
          'Certainly! You can exchange it within 14 days as long as you keep the receipt. Shall I pack this for you?',
          'Thank the assistant and confirm how you will pay.'
        ),
        (
          'Thank you for shopping with us today! Here is your receipt. Have a wonderful day!',
          'Give a friendly thank you and goodbye.'
        ),
      ],
    ),
    AiScenario(
      id: 'college_conversation',
      title: 'College Conversation',
      subtitle: 'Talk with professors, classmates, and project partners clearly.',
      categoryKey: 'college',
      difficulty: 'Beginner',
      roleLabel: 'Professor',
      openingLine:
          'Hi there! Come on in. You mentioned wanting to discuss your semester project idea?',
      openingTip:
          'Be respectful and clear when summarizing your idea or asking for feedback.',
      starterReplies: [
        'Good morning, Professor. Yes, I wanted feedback on my project topic.',
        'Thank you for meeting me. I am unsure how to narrow down my research scope.',
        'Could I ask a question about the submission deadline?',
      ],
      followUpBank: [
        (
          'That is a very practical topic. What specific problem are you hoping your project will solve?',
          'Explain your objective in one or two clear sentences.'
        ),
        (
          'Good thinking. I recommend starting with a small working prototype before adding extra features.',
          'Acknowledge advice politely and ask a follow-up question.'
        ),
        (
          'The milestone review is next Wednesday. Please bring a short summary slide and demo notes.',
          'Repeat the deadline to confirm you heard it accurately.'
        ),
        (
          'Sounds like you are on the right track. Email me if you have any questions before then!',
          'Thank the professor for their time and guidance.'
        ),
      ],
    ),
    AiScenario(
      id: 'daily_life_conversation',
      title: 'Daily Life Conversation',
      subtitle: 'Practice relaxed small talk, plans, hobbies, and friendly replies.',
      categoryKey: 'daily',
      difficulty: 'Beginner',
      roleLabel: 'Friend',
      openingLine:
          'Hey! Great to catch up with you. How has your week been going so far?',
      openingTip:
          'Share one brief highlight and ask an open question back to keep the chat natural.',
      starterReplies: [
        'Pretty busy with classes, but I am feeling good! How about you?',
        'It has been great! I started practicing spoken English every morning.',
        'A bit tiring, honestly, so I am looking forward to the weekend.',
      ],
      followUpBank: [
        (
          'Nice! Do you have any fun plans for the weekend, or are you planning to relax at home?',
          'Keep small talk warm by sharing details about hobbies or plans.'
        ),
        (
          'That sounds lovely! Have you watched any good movies or read anything interesting lately?',
          'Use natural connectors like "Actually," or "To be honest,".'
        ),
        (
          'I would definitely check that out! Maybe we could grab coffee sometime next week?',
          'Accept or politely suggest another day to stay friendly.'
        ),
        (
          'Awesome, it was really nice chatting with you! Take care and talk soon.',
          'Wrap up naturally with a cheerful closing.'
        ),
      ],
    ),
    AiScenario(
      id: 'doctor_appointment_call',
      title: 'Doctor Appointment Call',
      subtitle: 'Book a clinic visit, confirm the slot, and share basic details.',
      categoryKey: 'appointments',
      difficulty: 'Beginner',
      roleLabel: 'Clinic Receptionist',
      openingLine:
          'Good morning, City Care Clinic. How may I help you today?',
      openingTip:
          'Politely state that you would like to book or reschedule a doctor appointment.',
      starterReplies: [
        'Good morning. I would like to book an appointment with Dr. Rao.',
        'Hello, I need to reschedule my clinic visit for tomorrow.',
        'Hi, is there an available slot this evening for a general checkup?',
      ],
      followUpBank: [
        (
          'Certainly! May I have your full name and whether you are a new or returning patient?',
          'Say your name clearly and pause slightly between parts.'
        ),
        (
          'Thank you. We have openings tomorrow at 10:30 AM and 4:00 PM. Which time works better for you?',
          'Pick one specific slot and repeat it back to confirm.'
        ),
        (
          'Great, I have booked you in for that time. Please arrive ten minutes early with your ID.',
          'Thank the receptionist and confirm if you need to bring any reports.'
        ),
        (
          'No problem at all. We look forward to seeing you. Take care and goodbye!',
          'Close politely with a warm thank you.'
        ),
      ],
    ),
    AiScenario(
      id: 'customer_support_call',
      title: 'Customer Support Call',
      subtitle: 'Report an order issue clearly and request a polite resolution.',
      categoryKey: 'followups',
      difficulty: 'Intermediate',
      roleLabel: 'Support Agent',
      openingLine:
          'Thank you for calling SwiftShop customer support. My name is Maya. How can I assist you today?',
      openingTip:
          'State your issue calmly in one clear sentence before giving your order details.',
      starterReplies: [
        'Hi Maya, I am calling about an order that arrived damaged.',
        'Hello, my delivery is delayed and I would like to check its status.',
        'Hi, I received the wrong item and need help with a replacement.',
      ],
      followUpBank: [
        (
          'I am sorry to hear that! Could you please read out your order number slowly so I can pull it up?',
          'Group digits in twos or threes so they are easy to note down.'
        ),
        (
          'Thank you for confirming. Would you prefer a free replacement delivered in two days or a full refund?',
          'State your preferred option politely and ask about the timeline.'
        ),
        (
          'I have processed that right away. You will receive a confirmation SMS and email within five minutes.',
          'Ask if there is a reference number to keep for your records.'
        ),
        (
          'Your reference number is CS-4082. Thank you for calling SwiftShop, and have a pleasant day!',
          'Repeat the reference number once if helpful, then close warmly.'
        ),
      ],
    ),
    AiScenario(
      id: 'restaurant_booking_call',
      title: 'Restaurant Booking Call',
      subtitle: 'Reserve a table, state guest count, and confirm seating.',
      categoryKey: 'telephone',
      difficulty: 'Beginner',
      roleLabel: 'Host',
      openingLine:
          'Good evening, Spice Garden Restaurant. Would you like to place an order or reserve a table?',
      openingTip:
          'Mention the date, time, and number of guests right away.',
      starterReplies: [
        'Good evening. I would like to reserve a table for four tonight at 7:30 PM.',
        'Hello, do you have a table available for two this Saturday evening?',
        'Hi, can I book a quiet corner table for my family dinner tomorrow?',
      ],
      followUpBank: [
        (
          'Let me check our seating chart for you. Yes, we have availability! Under what name should I place the reservation?',
          'Spell your name slowly if it is uncommon.'
        ),
        (
          'Got it! Would you prefer indoor air-conditioned seating or our outdoor garden area?',
          'Share your seating or dietary preference clearly.'
        ),
        (
          'All set! Your table is reserved and we will hold it for fifteen minutes past the booking time.',
          'Confirm the time once more and thank the host.'
        ),
        (
          'Thank you for calling Spice Garden. We look forward to welcoming you!',
          'End warmly with "Thank you, see you then!"'
        ),
      ],
    ),
    AiScenario(
      id: 'delivery_driver_call',
      title: 'Delivery Call',
      subtitle: 'Share clear landmarks, gate directions, and drop-off notes.',
      categoryKey: 'daily',
      difficulty: 'Beginner',
      roleLabel: 'Delivery Partner',
      openingLine:
          'Hello, I am calling with your package delivery. I am near the main road—could you guide me to your building?',
      openingTip:
          'Give one clear landmark at a time instead of too many details at once.',
      starterReplies: [
        'Hi! Yes, go straight past the pharmacy and turn right into the second street.',
        'Hello, my building is the blue apartment right opposite the park gate.',
        'Hi, you can come up to the main gate and hand it to the security guard.',
      ],
      followUpBank: [
        (
          'Okay, I see the landmark now. Should I come to the front gate or wait near the parking area?',
          'Give a simple instruction so there is no confusion.'
        ),
        (
          'Understood, I will be there in two minutes. Could you confirm if there is an OTP for this order?',
          'Speak calmly and confirm clearly before hanging up.'
        ),
        (
          'Great, I have arrived right outside your gate. Thank you for the clear directions!',
          'Thank the driver politely for bringing your package.'
        ),
        (
          'You are welcome! Have a great rest of your day.',
          'Close naturally with "Thanks, you too! Bye."'
        ),
      ],
    ),
    AiScenario(
      id: 'team_meeting_update',
      title: 'Team Standup Meeting',
      subtitle: 'Share concise daily progress, next steps, and blockers.',
      categoryKey: 'office',
      difficulty: 'Beginner',
      roleLabel: 'Scrum Lead',
      openingLine:
          'Good morning, team! Ready for a quick update? What did you finish yesterday and what is your focus today?',
      openingTip:
          'Keep it simple: Yesterday I completed..., Today I am working on..., No blockers.',
      starterReplies: [
        'Good morning! Yesterday I finished the login screen, and today I am testing it.',
        'Hi everyone. I updated the report slides and today I will share them for review.',
        'Yesterday I fixed two bugs. I am currently waiting on feedback for the next task.',
      ],
      followUpBank: [
        (
          'Thanks for the clear update! Do you expect any blockers or need help from another teammate today?',
          'Be direct and polite if you need a quick review or answer.'
        ),
        (
          'Got it. Could you share a quick note in the team chat once that task is ready for review?',
          'Confirm when you will post the update.'
        ),
        (
          'Sounds great! Let us check in again tomorrow morning. Have a productive day!',
          'Close with a confident "Thank you, you too!"'
        ),
      ],
    ),
    AiScenario(
      id: 'leave_request_call',
      title: 'Requesting Leave',
      subtitle: 'Politely ask your manager for time off and explain handover.',
      categoryKey: 'office',
      difficulty: 'Beginner',
      roleLabel: 'Manager',
      openingLine:
          'Hi! You asked for a quick chat before the afternoon meeting. How can I help you?',
      openingTip:
          'State the exact date(s), the brief reason, and who will cover urgent work.',
      starterReplies: [
        'Thank you for making time. I would like to request leave this Friday for a family event.',
        'Hi, may I take one day off next Monday for a personal appointment?',
        'Good afternoon. I wanted to ask about taking two days of planned leave next week.',
      ],
      followUpBank: [
        (
          'Thanks for telling me early. Have you checked whether any deadlines fall on that day?',
          'Reassure your manager that key tasks will be completed beforehand.'
        ),
        (
          'That sounds well planned. Could you share a short handover list with your teammate before leaving?',
          'Say yes and name who will handle urgent requests.'
        ),
        (
          'Approved! Please mark it on the team calendar and enjoy your time off.',
          'Thank your manager warmly for their support.'
        ),
      ],
    ),
    AiScenario(
      id: 'client_followup_call',
      title: 'Client Follow-Up Call',
      subtitle: 'Confirm project feedback, handle changes, and agree on next steps.',
      categoryKey: 'workplace',
      difficulty: 'Intermediate',
      roleLabel: 'Client',
      openingLine:
          'Hello, thanks for following up! I just looked through the latest draft your team sent over.',
      openingTip:
          'Thank the client for reviewing it and invite honest, specific feedback.',
      starterReplies: [
        'Hi! Thank you for taking a look. What are your initial thoughts on the draft?',
        'Good morning! I am glad you received it. Are there any sections you would like us to adjust?',
        'Thanks for your time today. Let me note down any changes you would like.',
      ],
      followUpBank: [
        (
          'Overall it looks clean and clear. I would just like the summary section to be a little shorter.',
          'Acknowledge feedback positively using "Absolutely, we can..."'
        ),
        (
          'Also, could we include the updated delivery timeline on the final page?',
          'Repeat the requested change to make sure you got it right.'
        ),
        (
          'Perfect! When do you think you can send the revised version for final approval?',
          'Give a realistic date and offer to confirm by email.'
        ),
        (
          'That works well for me. Thank you for being so responsive—talk soon!',
          'Close warmly with a professional thank you.'
        ),
      ],
    ),
  ];

  static AiScenario? findScenario(String id) {
    for (final s in scenarios) {
      if (s.id == id) return s;
    }
    return null;
  }

  static AiReplyResult respond({
    required String scenarioId,
    required String userMessage,
    required int turnIndex,
  }) {
    final lower = userMessage.trim().toLowerCase();

    // Handle universal conversation intents first for natural feel.
    if (RegExp(r'\b(bye|goodbye|see you|talk later|have to go|catch you later)\b')
        .hasMatch(lower)) {
      return const AiReplyResult(
        reply:
            'It was great practicing with you! Keep speaking a few minutes every day, and have a wonderful day ahead. Goodbye!',
        coachingTip: 'Warm closings leave a confident lasting impression.',
      );
    }

    if (RegExp(r'\b(repeat|say that again|didn.?t catch|pardon|sorry what|speak slower)\b')
        .hasMatch(lower)) {
      return const AiReplyResult(
        reply:
            'Of course! Let me say that more clearly. Take your time and feel free to ask whenever you want me to repeat or rephrase something.',
        coachingTip:
            'Asking someone to repeat politely is a strength in real conversations.',
      );
    }

    if (RegExp(r'\b(thank you|thanks|appreciate)\b').hasMatch(lower) &&
        turnIndex >= 2 &&
        lower.split(RegExp(r'\s+')).length <= 7) {
      return const AiReplyResult(
        reply:
            'You are very welcome! Is there anything else you would like to practice or talk about?',
        coachingTip:
            'Good politeness! Always check if the other person needs anything else.',
      );
    }

    // Free Voice Conversation responses.
    if (scenarioId == freeVoiceScenarioId) {
      return _freeVoiceReply(lower, turnIndex);
    }

    // Scenario-specific contextual response.
    final scenario = findScenario(scenarioId);
    if (scenario == null) {
      return _freeVoiceReply(lower, turnIndex);
    }

    if (scenarioId == 'job_interview') {
      if (RegExp(r'\b(salary|pay|package|ctc)\b').hasMatch(lower)) {
        return const AiReplyResult(
          reply:
              'That is a fair question. We offer a competitive range based on experience and we will share full details in the next round. What excites you most about this role?',
          coachingTip:
              'When discussing salary, stay calm, flexible, and focused on value.',
        );
      }
      if (RegExp(r'\b(weakness|mistake|improve)\b').hasMatch(lower)) {
        return const AiReplyResult(
          reply:
              'Self-awareness is very important to us. It helps to explain what steps you are taking to improve that skill.',
          coachingTip: 'Pair any weakness with a concrete improvement habit.',
        );
      }
    } else if (scenarioId == 'shopping_conversation') {
      if (RegExp(r'\b(price|cost|how much|discount|expensive|cheap)\b')
          .hasMatch(lower)) {
        return const AiReplyResult(
          reply:
              'This item is forty-five dollars, and there is a ten percent student discount available today. Would you like to compare it with another option?',
          coachingTip:
              'Use "Could you tell me the price of..." for extra politeness.',
        );
      }
      if (RegExp(r'\b(return|refund|exchange|warranty)\b').hasMatch(lower)) {
        return const AiReplyResult(
          reply:
              'Yes, you can return or exchange it within 14 days with your receipt as long as it is unused.',
          coachingTip:
              'Clarifying return policies beforehand prevents misunderstandings.',
        );
      }
    } else if (scenarioId == 'telephone_conversation') {
      if (RegExp(r'\b(hold|wait|moment|minute)\b').hasMatch(lower)) {
        return const AiReplyResult(
          reply:
              'Yes, of course, I do not mind holding for a moment. Thank you for letting me know.',
          coachingTip: 'Always ask permission before putting a caller on hold.',
        );
      }
      if (RegExp(r'\b(message|call back|voicemail|unavailable)\b')
          .hasMatch(lower)) {
        return const AiReplyResult(
          reply:
              'Please let them know Arun called about tomorrow’s appointment, and ask them to call me back at 555-0142.',
          coachingTip: 'Repeat phone numbers slowly to prevent mistakes.',
        );
      }
    }

    final bank = scenario.followUpBank;
    final entry = bank[turnIndex % bank.length];
    return AiReplyResult(reply: entry.$1, coachingTip: entry.$2);
  }

  static AiReplyResult _freeVoiceReply(String lower, int turnIndex) {
    if (RegExp(r'\b(hello|hi|hey|good morning|good afternoon|good evening)\b')
        .hasMatch(lower) && turnIndex == 0) {
      return const AiReplyResult(
        reply:
            'Hello! It is great to hear your voice. How are you doing today, and what would you like to talk about?',
        coachingTip:
            'Try answering with a short feeling plus one topic you want to discuss.',
      );
    }
    if (RegExp(r'\b(my name is|i am|i.?m)\b').hasMatch(lower) &&
        RegExp(r'\b(student|college|studying|work|engineer|developer|teacher)\b')
            .hasMatch(lower)) {
      return const AiReplyResult(
        reply:
            'Nice to meet you! That sounds like an exciting path. What do you enjoy most about your studies or work right now?',
        coachingTip:
            'Follow up with specific verbs like "build", "learn", "design", or "manage".',
      );
    }
    if (RegExp(r'\b(how are you|how is it going|how do you do)\b').hasMatch(lower)) {
      return const AiReplyResult(
        reply:
            'I am doing great, thank you for asking! Tell me about one thing that went well for you today.',
        coachingTip:
            'Asking "How are you?" back keeps a conversation balanced and warm.',
      );
    }
    if (RegExp(r'\b(interview|job|career|resume)\b').hasMatch(lower)) {
      return const AiReplyResult(
        reply:
            'Interview practice is a great choice! Imagine I am your interviewer: what is one project you are proud of?',
        coachingTip:
            'Highlight your personal contribution using "I designed" or "I led".',
      );
    }
    if (RegExp(r'\b(phone|call|calling|caller|voicemail)\b').hasMatch(lower)) {
      return const AiReplyResult(
        reply:
            'Telephone English gets much easier with rhythm. Try greeting, stating your name, and asking how you can help in one smooth line.',
        coachingTip: 'Keep your pace calm and articulate names slowly on calls.',
      );
    }
    if (RegExp(r'\b(college|class|exam|professor|university|campus)\b')
        .hasMatch(lower)) {
      return const AiReplyResult(
        reply:
            'Campus life gives you so many chances to practice speaking! Are you preparing for a presentation, group project, or exam?',
        coachingTip:
            'Use transition phrases like "First of all," and "In addition,". ',
      );
    }
    if (RegExp(r'\b(hobby|hobbies|music|movie|sport|game|travel|book|read)\b')
        .hasMatch(lower)) {
      return const AiReplyResult(
        reply:
            'That sounds really fun! How did you first get interested in that?',
        coachingTip:
            'Share a short story in the past tense ("I started because...").',
      );
    }
    if (RegExp(r'\b(weather|rain|hot|cold|sunny)\b').hasMatch(lower)) {
      return const AiReplyResult(
        reply:
            'Weather is a classic way to start a polite conversation! Do you prefer rainy days or sunny weather?',
        coachingTip: 'Follow small talk with a light, easy-to-answer question.',
      );
    }
    if (RegExp(r'\b(nervous|scared|difficult|hard|shy|mistake)\b')
        .hasMatch(lower)) {
      return const AiReplyResult(
        reply:
            'It is completely normal to feel nervous at first. Making small mistakes means you are actively learning—keep going, you are doing great!',
        coachingTip:
            'Pause for one second before speaking to keep your tone steady.',
      );
    }
    if (RegExp(r'\b(who are you|your name|what is your name)\b')
        .hasMatch(lower)) {
      return const AiReplyResult(
        reply:
            'I am Callora, your friendly English speaking partner! I am here to chat with you anytime so you can speak naturally and build confidence.',
        coachingTip:
            'Try introducing yourself right back with your name and one thing you enjoy.',
      );
    }
    if (RegExp(r'\b(food|eat|eating|cook|cooking|breakfast|lunch|dinner|coffee|tea)\b')
        .hasMatch(lower)) {
      return const AiReplyResult(
        reply:
            'Talking about food always makes for a warm conversation! What is your favorite dish or drink when you want to relax?',
        coachingTip:
            'Use descriptive words like "homemade", "spicy", "comforting", or "fresh".',
      );
    }
    if (RegExp(r'\b(weekend|saturday|sunday|holiday|vacation|morning|evening|routine)\b')
        .hasMatch(lower)) {
      return const AiReplyResult(
        reply:
            'That sounds nice! How do you usually like to spend your free time or start your morning?',
        coachingTip:
            'Time words like "usually", "sometimes", and "on weekends" make routines clear.',
      );
    }
    if (RegExp(r'\b(family|friend|friends|parents|brother|sister|home)\b')
        .hasMatch(lower)) {
      return const AiReplyResult(
        reply:
            'Spending time with family and friends is so important. What is something fun you did together recently?',
        coachingTip:
            'Practice speaking warmly using short past-tense stories.',
      );
    }
    if (RegExp(r'\b(happy|excited|great|good|awesome|wonderful|proud)\b')
        .hasMatch(lower)) {
      return const AiReplyResult(
        reply:
            'I am so glad to hear that! Tell me what made your day feel so good.',
        coachingTip:
            'Sharing positive details keeps everyday English light and natural.',
      );
    }
    if (RegExp(r'\b(tired|busy|stress|stressed|exhausted|long day)\b')
        .hasMatch(lower)) {
      return const AiReplyResult(
        reply:
            'It sounds like you have had a full day. Take a deep breath—what is one simple thing that helps you unwind?',
        coachingTip:
            'Expressing feelings calmly is great practice for real conversations.',
      );
    }
    if (RegExp(r'\b(help|advice|tip|improve|learn|fluent|practice)\b')
        .hasMatch(lower)) {
      return const AiReplyResult(
        reply:
            'You are already doing the best thing by speaking out loud! Try short five-minute chats every day and do not worry about being perfect.',
        coachingTip:
            'Consistency beats perfection when building natural speaking fluency.',
      );
    }

    const prompts = [
      AiReplyResult(
        reply:
            'I hear you clearly! Could you tell me a little more about that in one or two extra sentences?',
        coachingTip:
            'Expanding your answers builds fluency faster than one-word replies.',
      ),
      AiReplyResult(
        reply:
            'That is an interesting point. How would you explain that to a classmate or colleague over the phone?',
        coachingTip:
            'Try using linking words like "because", "however", and "for example".',
      ),
      AiReplyResult(
        reply:
            'Nice phrasing! Let us continue: what is your next goal for improving your English communication this week?',
        coachingTip: 'Set small daily goals like 5 new words or 1 short call.',
      ),
      AiReplyResult(
        reply:
            'Great practice! If you want a structured challenge, try saying that again in a more formal, workplace-friendly way.',
        coachingTip:
            'Formal alternatives often replace "can you" with "could you please".',
      ),
      AiReplyResult(
        reply:
            'I really like how naturally you shared that. What happened next, or how did it make you feel?',
        coachingTip:
            'Adding feelings and reactions makes spoken English sound friendly and real.',
      ),
    ];
    return prompts[turnIndex % prompts.length];
  }
}
