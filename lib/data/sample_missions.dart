import 'package:mindtrace/models/mission_model.dart';

/// Structured mission catalog. Adding a new mission here automatically exposes
/// it across the reusable mission engine without modifying UI screens.
const List<Mission> kSampleMissions = [
  Mission(
    id: 'm001',
    code: 'MISSION 001',
    title: 'The Missing Detail',
    description:
        'Study a dimly lit study room for a few seconds, then recall exact object details.',
    category: MissionCategory.observation,
    difficulty: MissionDifficulty.rookie,
    estimatedMinutes: 3,
    xpReward: 120,
    interactionType: MissionInteractionType.sceneRecall,
    sceneKey: 'detective_study',
    previewSeconds: 8,
    briefing:
        'You will see a room illustration for 8 seconds. Scan deliberately: count objects, notice colors, and check the clock before it disappears.',
    questions: [
      MissionQuestion(
        prompt: 'What time was displayed on the wall clock?',
        options: ['3:00', '9:15', '10:10', '6:30'],
        correctIndex: 2,
        explanation:
            'The hour hand pointed toward 10 and the minute hand toward 2, showing 10:10.',
      ),
      MissionQuestion(
        prompt: 'Which object rested on the left side of the desk?',
        options: [
          'A red mug',
          'A stack of books',
          'A brass key',
          'A blue folder',
        ],
        correctIndex: 0,
        explanation:
            'A crimson/red coffee mug stood on the left side of the desk near the lamp.',
      ),
      MissionQuestion(
        prompt: 'How many books were stacked on the right side of the desk?',
        options: ['Two', 'Three', 'Four', 'Five'],
        correctIndex: 1,
        explanation:
            'Three stacked books sat on the right side of the desk beside the glowing lamp.',
      ),
    ],
  ),
  Mission(
    id: 'm002',
    code: 'MISSION 002',
    title: 'The Contradictory Clues',
    description:
        'Review four statements from an archival library incident and isolate the supported deduction.',
    category: MissionCategory.deduction,
    difficulty: MissionDifficulty.analyst,
    estimatedMinutes: 4,
    xpReward: 150,
    interactionType: MissionInteractionType.clueDeduction,
    briefing:
        'A rare ledger vanished between 8:00 PM and 8:30 PM. Avoid assumptions—only accept conclusions supported by every clue.',
    clues: [
      'Clue 1: The automated door log records only two badge entries between 7:45 PM and 8:45 PM: Elena (7:55 PM) and Marcus (8:18 PM).',
      'Clue 2: The security motion sensor inside the vault stayed quiet until 8:19 PM.',
      'Clue 3: Marcus says he entered only to pick up his umbrella and left before the rain stopped.',
      'Clue 4: Rain stopped completely at 8:05 PM, confirmed by street-level courtyard cameras.',
    ],
    questions: [
      MissionQuestion(
        prompt: 'Which conclusion is best supported by the evidence?',
        options: [
          'Elena definitely took the ledger because she entered first.',
          'Marcus gave a statement contradicted by both sensor and weather logs.',
          'The door log must be broken since nobody entered before 8:18 PM.',
          'Both individuals worked together inside the vault at 8:00 PM.',
        ],
        correctIndex: 1,
        explanation:
            'Marcus entered at 8:18 PM, 13 minutes after the rain stopped, and the vault motion sensor triggered one minute later at 8:19 PM. That directly contradicts his timeline.',
      ),
      MissionQuestion(
        prompt: 'What is the most disciplined next step before accusing anyone?',
        options: [
          'Announce the suspect publicly to force a confession.',
          'Ignore the courtyard footage as irrelevant.',
          'Verify whether the motion sensor had a calibration delay and inspect exit logs.',
          'Assume the ledger was never in the vault.',
        ],
        correctIndex: 2,
        explanation:
            'Strong thinkers verify instrument reliability and gather exit data before turning a contradiction into a final accusation.',
      ),
    ],
  ),
  Mission(
    id: 'm003',
    code: 'MISSION 003',
    title: 'The Difficult Conversation',
    description:
        'Navigate a tense workplace disagreement using calm framing and active listening.',
    category: MissionCategory.communication,
    difficulty: MissionDifficulty.analyst,
    estimatedMinutes: 5,
    xpReward: 140,
    interactionType: MissionInteractionType.conversationBuilder,
    briefing:
        'Choose the strongest reply, then draft your own version. The academy evaluates tone, curiosity, and clarity.',
    conversationContext:
        'A teammate interrupts you in a project review and says: "Your timeline is unrealistic. Nobody asked the engineering team if this was even possible."',
    feedbackRubric: [
      'understand',
      'hear',
      'clarify',
      'together',
      'constraint',
      'priority',
      'perspective',
      'timeline',
      'review',
      'share',
    ],
    questions: [
      MissionQuestion(
        prompt: 'Which response keeps the room constructive and grounded?',
        options: [
          'You clearly did not read the briefing I sent last week.',
          'Fair point to flag constraints. Which part feels tightest so we can adjust the plan together?',
          'Let us just move on and talk about this after the launch.',
          'If engineering cannot meet deadlines, we should escalate this right now.',
        ],
        correctIndex: 1,
        explanation:
            'Acknowledging the concern without defensiveness shifts the conversation from blame to collaborative problem-solving.',
      ),
    ],
  ),
  Mission(
    id: 'm004',
    code: 'MISSION 004',
    title: 'Night Lobby Scan',
    description:
        'Memorize details inside a quiet late-night atrium before the lights dim.',
    category: MissionCategory.observation,
    difficulty: MissionDifficulty.analyst,
    estimatedMinutes: 3,
    xpReward: 130,
    interactionType: MissionInteractionType.sceneRecall,
    sceneKey: 'night_lobby',
    previewSeconds: 8,
    briefing:
        'Focus on structural count, lighting color, and the lone object left near the bench.',
    questions: [
      MissionQuestion(
        prompt: 'How many glowing windows appeared on the upper balcony?',
        options: ['Two', 'Three', 'Four', 'Five'],
        correctIndex: 2,
        explanation: 'Four lit vertical windows lined the upper gallery wall.',
      ),
      MissionQuestion(
        prompt: 'What item sat on the lobby bench?',
        options: ['A briefcase', 'A newspaper', 'A green hat', 'A tablet'],
        correctIndex: 0,
        explanation:
            'A dark briefcase with a bright blue clasp sat on the left side of the bench.',
      ),
    ],
  ),
  Mission(
    id: 'm005',
    code: 'MISSION 005',
    title: 'Signal Chain',
    description:
        'Memorize an ordered sequence of acoustic and visual cues and rebuild it accurately.',
    category: MissionCategory.memory,
    difficulty: MissionDifficulty.rookie,
    estimatedMinutes: 2,
    xpReward: 110,
    interactionType: MissionInteractionType.sequenceMemory,
    previewSeconds: 6,
    briefing:
        'Anchor each cue to a quick mental story in order. When the sequence hides, tap items in the exact original order.',
    sequenceItems: [
      'Blue Lantern',
      'Open Ledger',
      'Brass Key',
      'Rainy Window',
      'Pocket Watch',
    ],
  ),
  Mission(
    id: 'm006',
    code: 'MISSION 006',
    title: 'The Quiet Stakeholder',
    description:
        'Spot unspoken hesitation in a cross-functional meeting and choose the right move.',
    category: MissionCategory.socialIntelligence,
    difficulty: MissionDifficulty.analyst,
    estimatedMinutes: 4,
    xpReward: 145,
    interactionType: MissionInteractionType.clueDeduction,
    briefing:
        'Social intelligence means noticing who is silent, what incentives shape the room, and making it safe to speak.',
    clues: [
      'Clue 1: Everyone praises the new launch date except Nora, the lead QA analyst, who says "Okay, sure" without looking up.',
      'Clue 2: Earlier that week, Nora sent a brief note warning about an unresolved payment edge case.',
      'Clue 3: The director is eager to wrap the meeting in two minutes.',
    ],
    questions: [
      MissionQuestion(
        prompt: 'What is the highest-value action to take?',
        options: [
          'Assume silence means agreement and finalize the schedule.',
          'Call out Nora sharply in front of everyone for not speaking up.',
          'Briefly invite Nora’s risk check: "Nora, before we lock this, does the payment edge case affect launch readiness?"',
          'Wait until launch morning to revisit QA concerns.',
        ],
        correctIndex: 2,
        explanation:
            'A specific, calm invitation respects the tight clock while giving the quiet expert room to surface a critical risk.',
      ),
    ],
  ),
  Mission(
    id: 'm007',
    code: 'MISSION 007',
    title: 'Alibi Friction',
    description:
        'Separate true logical contradictions from harmless coincidence in a case brief.',
    category: MissionCategory.deduction,
    difficulty: MissionDifficulty.advanced,
    estimatedMinutes: 5,
    xpReward: 175,
    interactionType: MissionInteractionType.clueDeduction,
    briefing:
        'Watch for subtle phrasing. A fact that sounds suspicious is not always proof.',
    clues: [
      'Clue 1: A prototype notebook disappeared from Lab B during a power outage from 9:00 PM to 9:12 PM.',
      'Clue 2: The backup generator lights only the corridor, not Lab B.',
      'Clue 3: Devon claimed he saw the notebook’s handwritten blue ink title clearly inside Lab B at 9:06 PM.',
      'Clue 4: Priya admitted she walked through the corridor at 9:05 PM but could not see inside Lab B.',
    ],
    questions: [
      MissionQuestion(
        prompt: 'Whose statement contains a direct physical impossibility?',
        options: [
          'Priya, because she admitted walking through the corridor.',
          'Devon, because reading ink color inside an unlit room during the outage is unsupported.',
          'Neither statement conflicts with the clues.',
          'Both statements are impossible under the outage timeline.',
        ],
        correctIndex: 1,
        explanation:
            'Lab B had no backup lighting between 9:00 PM and 9:12 PM, making Devon’s claim of seeing blue ink at 9:06 PM inconsistent with the environment.',
      ),
    ],
  ),
  Mission(
    id: 'm008',
    code: 'MISSION 008',
    title: 'Holding the Pause',
    description:
        'Practice confident, composed responses when put on the spot with a sharp question.',
    category: MissionCategory.confidence,
    difficulty: MissionDifficulty.rookie,
    estimatedMinutes: 4,
    xpReward: 125,
    interactionType: MissionInteractionType.conversationBuilder,
    briefing:
        'Confidence is rarely loudness. It is comfort with a brief pause and honest precision.',
    conversationContext:
        'During a presentation, a senior reviewer asks a niche statistical question you do not have memorized: "What is the exact variance across last quarter’s cohort?"',
    feedbackRubric: [
      'follow',
      'exact',
      'verify',
      'today',
      'share',
      'confirm',
      'data',
      'guess',
    ],
    questions: [
      MissionQuestion(
        prompt: 'Which answer builds the most credibility?',
        options: [
          'Make up a plausible range so the room keeps moving.',
          'Apologize repeatedly for being unprepared.',
          'I do not want to guess the exact variance. I will pull the verified figure right after this meeting and share it with the slide.',
          'Change the topic quickly without answering.',
        ],
        correctIndex: 2,
        explanation:
            'Clear boundaries plus a concrete follow-up commitment signal poise, integrity, and preparation.',
      ),
    ],
  ),
  Mission(
    id: 'm009',
    code: 'MISSION 009',
    title: 'Archive Shelf Recall',
    description:
        'Lock in a 6-step case filing sequence under tight time pressure.',
    category: MissionCategory.memory,
    difficulty: MissionDifficulty.analyst,
    estimatedMinutes: 3,
    xpReward: 145,
    interactionType: MissionInteractionType.sequenceMemory,
    previewSeconds: 7,
    briefing:
        'Chunk the 6 cues into two pairs of three to cut cognitive load.',
    sequenceItems: [
      'Red Seal',
      'Glass Prism',
      'North Map',
      'Silver Coin',
      'Cipher Card',
      'Velvet Box',
    ],
  ),
  Mission(
    id: 'm010',
    code: 'MISSION 010',
    title: 'Reading the Room',
    description:
        'Evaluate what social cue matters most when delivering constructive feedback.',
    category: MissionCategory.socialIntelligence,
    difficulty: MissionDifficulty.advanced,
    estimatedMinutes: 4,
    xpReward: 160,
    interactionType: MissionInteractionType.conversationBuilder,
    briefing:
        'People remember how feedback feels long after they forget every bullet point.',
    conversationContext:
        'A colleague worked late on a proposal that still misses the client’s main requirement. They look exhausted and ask: "So, ready to send?"',
    feedbackRubric: [
      'effort',
      'appreciate',
      'client',
      'requirement',
      'adjust',
      'focus',
      'together',
      'strong',
    ],
    questions: [
      MissionQuestion(
        prompt: 'Which opening sets the right balance of respect and honesty?',
        options: [
          'Not even close—you missed the whole point of the brief.',
          'The effort you put into this is clear and the structure is strong. Before we send, let us align section two with the client’s core requirement.',
          'Sure, send it now and we can apologize later if they notice.',
          'Let me rewrite the whole thing myself tonight.',
        ],
        correctIndex: 1,
        explanation:
            'Specific appreciation lowers defensiveness, while clearly naming the gap protects the quality of the outcome.',
      ),
    ],
  ),
  Mission(
    id: 'm011',
    code: 'MISSION 011',
    title: 'The Morning Transit Desk',
    description:
        'Spot color, count, and placement shifts in a stylized station desk scene.',
    category: MissionCategory.observation,
    difficulty: MissionDifficulty.advanced,
    estimatedMinutes: 3,
    xpReward: 155,
    interactionType: MissionInteractionType.sceneRecall,
    sceneKey: 'transit_desk',
    previewSeconds: 7,
    briefing:
        'Train peripheral vision: scan left-to-right once, then anchor top-to-bottom.',
    questions: [
      MissionQuestion(
        prompt: 'What color was the departure board status indicator?',
        options: ['Emerald green', 'Electric blue', 'Amber gold', 'Crimson red'],
        correctIndex: 2,
        explanation:
            'An amber status light stood beside the right side of the departure display.',
      ),
      MissionQuestion(
        prompt: 'How many vertical lockers appeared in the background?',
        options: ['Three', 'Four', 'Five', 'Six'],
        correctIndex: 1,
        explanation:
            'Four tall lockers lined the left wall behind the desk.',
      ),
    ],
  ),
  Mission(
    id: 'm012',
    code: 'MISSION 012',
    title: 'Boundary With Warmth',
    description:
        'Decline an overloaded request without guilt, hedging, or burning goodwill.',
    category: MissionCategory.confidence,
    difficulty: MissionDifficulty.analyst,
    estimatedMinutes: 4,
    xpReward: 135,
    interactionType: MissionInteractionType.conversationBuilder,
    briefing:
        'Healthy confidence lets you protect priorities clearly while keeping relationships intact.',
    conversationContext:
        'A friend asks you to take over their full weekend task on Friday evening: "Could you just handle this for me? You are way faster at it."',
    feedbackRubric: [
      'cannot',
      'weekend',
      'happy',
      'alternative',
      'monday',
      'review',
      'time',
      'boundary',
    ],
    questions: [
      MissionQuestion(
        prompt: 'Which reply sets a clean, respectful boundary?',
        options: [
          'Fine, I guess I can cancel my plans again.',
          'I cannot take over the whole task this weekend, but I am happy to spend 20 minutes helping you map the first step.',
          'Maybe, I will let you know tomorrow night.',
          'You always leave things until the last minute.',
        ],
        correctIndex: 1,
        explanation:
            'A direct "no" paired with an optional, realistic boundary offer maintains both self-respect and warmth.',
      ),
    ],
  ),
];
