/// Pipeline trace stages
enum TraceStage {
  preprocess,
  ocr,
  route,
  extract,
  validate,
  decide,
  act,
}

/// Trace step status
enum TraceStepStatus {
  done,
  running,
  flagged,
  skipped,
}

/// Decision action
enum DecisionAction {
  autoSaved,
  asked,
  sentToAssist,
}

/// Single trace step
class TraceStep {
  final TraceStage stage;
  final TraceStepStatus status;
  final int ms;
  final double? confidence;
  final String summary;
  final Map<String, dynamic> output;
  final String? imageRef;
  
  const TraceStep({
    required this.stage,
    required this.status,
    required this.ms,
    this.confidence,
    required this.summary,
    required this.output,
    this.imageRef,
  });
  
  factory TraceStep.fromJson(Map<String, dynamic> json) {
    return TraceStep(
      stage: TraceStage.values.firstWhere(
        (e) => e.name == json['stage'],
        orElse: () => TraceStage.preprocess,
      ),
      status: TraceStepStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TraceStepStatus.done,
      ),
      ms: json['ms'] as int,
      confidence: json['confidence'] != null ? (json['confidence'] as num).toDouble() : null,
      summary: json['summary'] as String,
      output: Map<String, dynamic>.from(json['output'] ?? {}),
      imageRef: json['image_ref'] as String?,
    );
  }
  
  Map<String, dynamic> toJson() => {
    'stage': stage.name,
    'status': status.name,
    'ms': ms,
    'confidence': confidence,
    'summary': summary,
    'output': output,
    'image_ref': imageRef,
  };
}

/// Trace decision
class TraceDecision {
  final DecisionAction action;
  final List<String> reasonCodes;
  final String explanation;
  
  const TraceDecision({
    required this.action,
    required this.reasonCodes,
    required this.explanation,
  });
  
  factory TraceDecision.fromJson(Map<String, dynamic> json) {
    return TraceDecision(
      action: DecisionAction.values.firstWhere(
        (e) => e.name == json['action'],
        orElse: () => DecisionAction.autoSaved,
      ),
      reasonCodes: List<String>.from(json['reason_codes'] ?? []),
      explanation: json['explanation'] as String,
    );
  }
  
  Map<String, dynamic> toJson() => {
    'action': action.name,
    'reason_codes': reasonCodes,
    'explanation': explanation,
  };
}

/// Full trace for an entry
class Trace {
  final String runId;
  final String entryId;
  final DateTime startedAt;
  final String mode; // on_device, hub, cloud
  final int totalMs;
  final List<TraceStep> steps;
  final TraceDecision decision;
  
  const Trace({
    required this.runId,
    required this.entryId,
    required this.startedAt,
    required this.mode,
    required this.totalMs,
    required this.steps,
    required this.decision,
  });
  
  factory Trace.fromJson(Map<String, dynamic> json) {
    return Trace(
      runId: json['run_id'] as String,
      entryId: json['entry_id'] as String,
      startedAt: DateTime.parse(json['started_at'] as String),
      mode: json['mode'] as String,
      totalMs: json['total_ms'] as int,
      steps: (json['steps'] as List).map((s) => TraceStep.fromJson(s)).toList(),
      decision: TraceDecision.fromJson(json['decision']),
    );
  }
  
  Map<String, dynamic> toJson() => {
    'run_id': runId,
    'entry_id': entryId,
    'started_at': startedAt.toIso8601String(),
    'mode': mode,
    'total_ms': totalMs,
    'steps': steps.map((s) => s.toJson()).toList(),
    'decision': decision.toJson(),
  };
}

/// Run summary
class RunSummaryModel {
  final String runId;
  final String entryId;
  final String title;
  final DateTime startedAt;
  final int totalMs;
  final DecisionAction decisionAction;
  final bool flagged;
  
  const RunSummaryModel({
    required this.runId,
    required this.entryId,
    required this.title,
    required this.startedAt,
    required this.totalMs,
    required this.decisionAction,
    required this.flagged,
  });
  
  factory RunSummaryModel.fromJson(Map<String, dynamic> json) {
    return RunSummaryModel(
      runId: json['run_id'] as String,
      entryId: json['entry_id'] as String,
      title: json['title'] as String,
      startedAt: DateTime.parse(json['started_at'] as String),
      totalMs: json['total_ms'] as int,
      decisionAction: DecisionAction.values.firstWhere(
        (e) => e.name == json['decision_action'],
        orElse: () => DecisionAction.autoSaved,
      ),
      flagged: json['flagged'] as bool,
    );
  }
}