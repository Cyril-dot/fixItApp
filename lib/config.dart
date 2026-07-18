/// ═══════════════════════════════════════════════════════════════
/// FixIt configuration — put your keys here.
/// ═══════════════════════════════════════════════════════════════

/// NVIDIA API key (build.nvidia.com) — powers the AI assistant.
const String kDefaultNvidiaApiKey = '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';

/// Arkesel SMS API key (sms.arkesel.com dashboard → SMS API).
/// Used for real OTP delivery during sign-up.
/// Leave as-is to run in demo mode (any 6-digit code accepted).
const String kArkeselApiKey = ''; // not needed — key is stored in the Cloudflare Worker secret

/// Your approved Arkesel Sender ID (max 11 characters).
const String kArkeselSenderId = 'TRANSACT';

/// SMS proxy URL (Cloudflare Worker from sms_proxy/worker.js).
/// REQUIRED for web builds — browsers block sms.arkesel.com directly (CORS).
/// Example: 'https://fixit-sms.yourname.workers.dev'
/// Leave empty to call Arkesel directly (works on Android/iOS only).
const String kSmsProxyUrl = 'https://fixit-sms.chukwukaottih.workers.dev';
