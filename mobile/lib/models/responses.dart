/// Features available in the app
class Features {
  final bool ocrOnDevice;
  final bool agentLoop;
  final bool mathInvariants;
  final bool cloudAssist;
  final bool whereAmI;
  final bool khata;
  final bool vaultSync;
  final bool speechTranscribe;
  final bool pokedex;
  final bool stageImages;
  
  const Features({
    required this.ocrOnDevice,
    required this.agentLoop,
    required this.mathInvariants,
    required this.cloudAssist,
    required this.whereAmI,
    required this.khata,
    required this.vaultSync,
    required this.speechTranscribe,
    required this.pokedex,
    required this.stageImages,
  });
  
  factory Features.fromJson(Map<String, dynamic> json) {
    return Features(
      ocrOnDevice: json['ocr_on_device'] as bool? ?? false,
      agentLoop: json['agent_loop'] as bool? ?? false,
      mathInvariants: json['math_invariants'] as bool? ?? false,
      cloudAssist: json['cloud_assist'] as bool? ?? false,
      whereAmI: json['where_am_i'] as bool? ?? false,
      khata: json['khata'] as bool? ?? false,
      vaultSync: json['vault_sync'] as bool? ?? false,
      speechTranscribe: json['speech_transcribe'] as bool? ?? false,
      pokedex: json['pokedex'] as bool? ?? false,
      stageImages: json['stage_images'] as bool? ?? false,
    );
  }
  
  Map<String, dynamic> toJson() => {
    'ocr_on_device': ocrOnDevice,
    'agent_loop': agentLoop,
    'math_invariants': mathInvariants,
    'cloud_assist': cloudAssist,
    'where_am_i': whereAmI,
    'khata': khata,
    'vault_sync': vaultSync,
    'speech_transcribe': speechTranscribe,
    'pokedex': pokedex,
    'stage_images': stageImages,
  };
}

/// Capabilities response
class Capabilities {
  final String contract;
  final String mode; // hub, mock, cloud
  final DateTime serverTime;
  final Features features;
  
  const Capabilities({
    required this.contract,
    required this.mode,
    required this.serverTime,
    required this.features,
  });
  
  factory Capabilities.fromJson(Map<String, dynamic> json) {
    return Capabilities(
      contract: json['contract'] as String,
      mode: json['mode'] as String,
      serverTime: DateTime.parse(json['server_time'] as String),
      features: Features.fromJson(json['features']),
    );
  }
}

/// Claim in the ledger
class Claim {
  final String id;
  final String claim;
  final String mode; // offline, online, both
  final String status; // pass, fail, not_run
  final String testRef;
  final DateTime? lastPassAt;
  final Map<String, dynamic>? evidence;
  
  const Claim({
    required this.id,
    required this.claim,
    required this.mode,
    required this.status,
    required this.testRef,
    this.lastPassAt,
    this.evidence,
  });
  
  factory Claim.fromJson(Map<String, dynamic> json) {
    return Claim(
      id: json['id'] as String,
      claim: json['claim'] as String,
      mode: json['mode'] as String,
      status: json['status'] as String,
      testRef: json['test_ref'] as String,
      lastPassAt: json['last_pass_at'] != null 
          ? DateTime.parse(json['last_pass_at'] as String) 
          : null,
      evidence: json['evidence'] != null 
          ? Map<String, dynamic>.from(json['evidence'] as Map)
          : null,
    );
  }
}

/// Claims response
class ClaimsResponse {
  final DateTime asOf;
  final List<Claim> items;
  
  const ClaimsResponse({
    required this.asOf,
    required this.items,
  });
  
  factory ClaimsResponse.fromJson(Map<String, dynamic> json) {
    return ClaimsResponse(
      asOf: DateTime.parse(json['as_of'] as String),
      items: (json['items'] as List).map((c) => Claim.fromJson(c)).toList(),
    );
  }
}

/// Metrics response
class MetricsResponse {
  final DateTime asOf;
  final String device;
  final int nTraces;
  final bool measured;
  final double? zeroTapRate;
  final double? clarificationsPerEntry;
  final int? clashesCaught;
  final int? silentFailures;
  final double? suggestionsAcceptedRate;
  final Map<String, int?> latencyMs;
  
  const MetricsResponse({
    required this.asOf,
    required this.device,
    required this.nTraces,
    required this.measured,
    this.zeroTapRate,
    this.clarificationsPerEntry,
    this.clashesCaught,
    this.silentFailures,
    this.suggestionsAcceptedRate,
    required this.latencyMs,
  });
  
  factory MetricsResponse.fromJson(Map<String, dynamic> json) {
    return MetricsResponse(
      asOf: DateTime.parse(json['as_of'] as String),
      device: json['device'] as String,
      nTraces: json['n_traces'] as int,
      measured: json['measured'] as bool,
      zeroTapRate: json['zero_tap_rate'] != null ? (json['zero_tap_rate'] as num).toDouble() : null,
      clarificationsPerEntry: json['clarifications_per_entry'] != null ? (json['clarifications_per_entry'] as num).toDouble() : null,
      clashesCaught: json['clashes_caught'] as int?,
      silentFailures: json['silent_failures'] as int?,
      suggestionsAcceptedRate: json['suggestions_accepted_rate'] != null ? (json['suggestions_accepted_rate'] as num).toDouble() : null,
      latencyMs: {
        'p50': json['latency_ms']?['p50'] as int?,
        'p95': json['latency_ms']?['p95'] as int?,
      },
    );
  }
}

/// Sync status
class SyncStatusResponse {
  final String mode;
  final int outboxWaiting;
  final DateTime? lastSyncAt;
  final String? vaultHash;
  final bool cloudEnabled;
  
  const SyncStatusResponse({
    required this.mode,
    required this.outboxWaiting,
    this.lastSyncAt,
    this.vaultHash,
    required this.cloudEnabled,
  });
  
  factory SyncStatusResponse.fromJson(Map<String, dynamic> json) {
    return SyncStatusResponse(
      mode: json['mode'] as String,
      outboxWaiting: json['outbox_waiting'] as int,
      lastSyncAt: json['last_sync_at'] != null 
          ? DateTime.parse(json['last_sync_at'] as String) 
          : null,
      vaultHash: json['vault_hash'] as String?,
      cloudEnabled: json['cloud']?['enabled'] as bool? ?? false,
    );
  }
}

/// Assist request
class AssistRequest {
  final String line;
  final String? context;
  
  const AssistRequest({
    required this.line,
    this.context,
  });
  
  Map<String, dynamic> toJson() => {
    'line': line,
    if (context != null) 'context': context,
  };
}

/// Assist response
class AssistResponse {
  final Map<String, dynamic> suggestion;
  final double confidence;
  
  const AssistResponse({
    required this.suggestion,
    required this.confidence,
  });
  
  factory AssistResponse.fromJson(Map<String, dynamic> json) {
    return AssistResponse(
      suggestion: Map<String, dynamic>.from(json['suggestion']),
      confidence: (json['confidence'] as num).toDouble(),
    );
  }
}

/// Confirm request
class ConfirmRequest {
  final String action; // confirm, discard
  final Map<String, dynamic>? edits;
  final Map<String, String>? choose; // sum: written|computed
  final bool acknowledgedCrop;
  
  const ConfirmRequest({
    required this.action,
    this.edits,
    this.choose,
    this.acknowledgedCrop = false,
  });
  
  Map<String, dynamic> toJson() => {
    'action': action,
    if (edits != null) 'edits': edits,
    if (choose != null) 'choose': choose,
    'acknowledged_crop': acknowledgedCrop,
  };
}

/// Sync now response
class SyncNowResponse {
  final bool ok;
  final String message;
  
  const SyncNowResponse({
    required this.ok,
    required this.message,
  });
  
  factory SyncNowResponse.fromJson(Map<String, dynamic> json) {
    return SyncNowResponse(
      ok: json['ok'] as bool,
      message: json['message'] as String,
    );
  }
}