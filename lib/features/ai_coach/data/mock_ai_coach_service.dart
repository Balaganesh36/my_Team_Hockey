import '../../../core/utils/date_formatters.dart';
import '../models/ai_coach_models.dart';

/// Abstraction ready for a real backend / AI API implementation later.
abstract class AICoachService {
  Future<AICoachMessage> generateReply(String prompt);
}

class MockAICoachService implements AICoachService {
  const MockAICoachService();

  static const List<String> suggestedQuestions = [
    'How can I improve my defensive skills?',
    'Give me a weekly hockey training plan.',
    'How can I improve my stamina?',
    'Explain defensive positioning.',
    'How can I improve my passing accuracy?',
    'Give me a warm-up routine.',
  ];

  @override
  Future<AICoachMessage> generateReply(String prompt) async {
    await Future<void>.delayed(const Duration(milliseconds: 550));
    final q = prompt.toLowerCase();
    final nowLabel = '${DateFormatters.formatTime(DateTime.now())} • Local Demo';

    if (q.contains('defensive skills') || q.contains('tackl')) {
      return AICoachMessage(
        id: 'AI-${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        timestamp: nowLabel,
        text:
            'Strong 1v1 field hockey defending relies on patience, body angle, and timing your jab rather than lunging.',
        keyPoints: const [
          'Approach at a 45° angle to steer the ball carrier toward the sideline and onto their reverse stick.',
          'Keep knees bent, chest low, and stick head hovering just above the turf with your left hand leading.',
          'Use a quick jab tackle the moment the attacker pushes the ball ahead during a dribble touch.',
        ],
        drillTitle: 'Channel & Jab Corridor (15 min)',
        drillSummary:
            '4 sets × 6 reps of 1v1 defending in a 10m channel. Focus on delaying the attacker before executing a clean flat-stick block.',
        followUps: const [
          'Explain defensive positioning.',
          'Give me a warm-up routine.',
        ],
      );
    }

    if (q.contains('weekly') || q.contains('training plan')) {
      return AICoachMessage(
        id: 'AI-${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        timestamp: nowLabel,
        text:
            'Here is a balanced 4-day club hockey training week combining ball mastery, repeat-sprint turf fitness, and tactical small-sided play.',
        keyPoints: const [
          'Mon — Technical Skills (50 min): Forehand/reverse carries, first-touch cushion receives, and slap-pass gates.',
          'Tue — Conditioning (40 min): 23m–50m repeat-sprint shuttles with sharp 180° turns and active recovery.',
          'Thu — Tactical & Set Pieces (60 min): 4v4 transition waves, circle defense, and penalty-corner routines.',
          'Sat — Match Prep / Scrimmage (60 min): Dynamic mobility, match-tempo halves, and full cool-down.',
        ],
        drillTitle: 'Weekly Recovery Note',
        drillSummary:
            'Schedule at least 48 hours between maximum-speed turf sprint sessions and finish every session with hip and hamstring mobility.',
        followUps: const [
          'How can I improve my stamina?',
          'Give me a warm-up routine.',
        ],
      );
    }

    if (q.contains('stamina') || q.contains('fitness') || q.contains('endurance')) {
      return AICoachMessage(
        id: 'AI-${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        timestamp: nowLabel,
        text:
            'Field hockey requires repeat-sprint stamina—short, explosive bursts across 15–35 meters followed by brief recovery jogs across four quarters.',
        keyPoints: const [
          'Train with 1:1.5 work-to-rest intervals rather than slow long-distance jogging.',
          'Practice staying low through 180° deceleration turns to avoid wasting momentum late in Q4.',
          'Add stick-in-hand ball carries during your final conditioning block so posture holds under fatigue.',
        ],
        drillTitle: '23m–50m Turf Shuttles (16 min)',
        drillSummary:
            '3 blocks × 6 shuttles at 90% effort with 20s rest between reps and 90s recovery between blocks.',
        followUps: const [
          'Give me a warm-up routine.',
          'How can I improve my passing accuracy?',
        ],
      );
    }

    if (q.contains('positioning') || q.contains('press') || q.contains('shape')) {
      return AICoachMessage(
        id: 'AI-${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        timestamp: nowLabel,
        text:
            'Effective defensive positioning protects the central corridor from the 23m line to the top of the shooting circle before pressing wide.',
        keyPoints: const [
          'Recover ball-side and goal-side immediately when possession turns over in midfield.',
          'Maintain compact vertical spacing between forwards, midfielders, and defenders so central split passes are blocked.',
          'Inside the shooting circle, stay stick-length close to attackers to deny deflection angles.',
        ],
        drillTitle: '3v4 Circle Overload Defense (15 min)',
        drillSummary:
            '4 waves × 3 minutes defending cutbacks and penalty-spot passes while calling switches clearly.',
        followUps: const [
          'How can I improve my defensive skills?',
          'How can I improve my passing accuracy?',
        ],
      );
    }

    if (q.contains('passing') || q.contains('accuracy') || q.contains('push')) {
      return AICoachMessage(
        id: 'AI-${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        timestamp: nowLabel,
        text:
            'Consistent passing accuracy comes from scanning before receiving, aligning your front shoulder toward the target, and keeping the stick head flat along the turf.',
        keyPoints: const [
          'Scan over both shoulders while the ball travels to you so your outlet choice is ready before contact.',
          'Place the ball off your back foot for power and follow through low to keep the ball flat and trappable.',
          'Aim one stride ahead of a moving teammate onto their forehand stick side.',
        ],
        drillTitle: '4-Cone Diamond One-Touch (12 min)',
        drillSummary:
            '3 × 4-minute rounds of cushion traps on the back foot and crisp push passes through 1.5m target gates.',
        followUps: const [
          'Give me a weekly hockey training plan.',
          'How can I improve my stamina?',
        ],
      );
    }

    if (q.contains('warm') || q.contains('routine') || q.contains('stretch')) {
      return AICoachMessage(
        id: 'AI-${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        timestamp: nowLabel,
        text:
            'A structured 12-minute field hockey warm-up prepares your hips, hamstrings, ankles, and stick-handling reactions for explosive turf speed.',
        keyPoints: const [
          'Minutes 1–4: Light turf jog, side shuffles, carioca steps, and open/close hip gates.',
          'Minutes 5–8: Walking hamstring scoops, world’s greatest stretch, and ankle pogo hops.',
          'Minutes 9–12: Progressive 15m accelerations plus 2-touch stick passing pairs at match speed.',
        ],
        drillTitle: 'Pre-Kickoff Sharpness Block (3 min)',
        drillSummary:
            'Finish with 4 × 10m reaction starts with stick in hand so your first quarter starts at full tempo.',
        followUps: const [
          'How can I improve my defensive skills?',
          'How can I improve my passing accuracy?',
        ],
      );
    }

    return AICoachMessage(
      id: 'AI-${DateTime.now().millisecondsSinceEpoch}',
      isUser: false,
      timestamp: nowLabel,
      text:
          'Here is a practical field hockey breakdown for "$prompt" (local demo response). Focus on low body posture, early scanning before receiving, and crisp flat-stick execution.',
      keyPoints: const [
        'Start with 10 minutes of tight-space ball control before moving into match-speed drills.',
        'Scan your passing lanes early so your first touch opens space away from defenders.',
        'Communicate clearly with nearby teammates during transitions.',
      ],
      drillTitle: 'Pressure Receive & Release (14 min)',
      drillSummary:
          'Receive moving passes under passive defender pressure, take one directional touch out of reach, and deliver a flat push pass.',
      followUps: const [
        'How can I improve my defensive skills?',
        'Give me a weekly hockey training plan.',
        'Give me a warm-up routine.',
      ],
    );
  }
}
