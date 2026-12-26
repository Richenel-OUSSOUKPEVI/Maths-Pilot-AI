import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.45.0';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

interface TutorChatBody {
  conversation_id?: unknown;
  student_message_id?: unknown;
}

function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}

function isUuid(value: unknown): value is string {
  return (
    typeof value === 'string' &&
    /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(value)
  );
}

function normalizeText(value: unknown): string {
  return typeof value === 'string' ? value.trim() : '';
}

function sanitizeDiagnostic(value: unknown, sensitiveValues: string[]): string | undefined {
  if (typeof value !== 'string' || !value.trim()) return undefined;

  let diagnostic = value;
  for (const sensitiveValue of sensitiveValues) {
    if (sensitiveValue) diagnostic = diagnostic.replaceAll(sensitiveValue, '[REDACTED]');
  }

  return diagnostic
    .replace(/Bearer\s+\S+/gi, 'Bearer [REDACTED]')
    .replace(/[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/gi, '[REDACTED_EMAIL]')
    .replace(
      /\b[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}\b/gi,
      '[REDACTED_ID]',
    )
    .replace(/\+?\d[\d\s().-]{7,}\d/g, '[REDACTED_NUMBER]')
    .slice(0, 500);
}

function getRecord(value: unknown): Record<string, unknown> | null {
  return typeof value === 'object' && value !== null ? (value as Record<string, unknown>) : null;
}

function providerErrorResponse(status: number): {
  status: number;
  message: string;
  code: string;
} {
  if (status === 400) {
    return {
      status: 502,
      message: 'Gemini a rejeté la requête. Vérifiez la configuration du modèle.',
      code: 'GEMINI_REQUEST_REJECTED',
    };
  }
  if (status === 401 || status === 403) {
    return {
      status: 502,
      message: 'La clé Gemini est invalide ou ne permet pas cet appel.',
      code: 'GEMINI_CREDENTIALS_REJECTED',
    };
  }
  if (status === 404) {
    return {
      status: 502,
      message: 'Le modèle Gemini configuré est introuvable ou indisponible.',
      code: 'GEMINI_MODEL_UNAVAILABLE',
    };
  }
  if (status === 429) {
    return {
      status: 429,
      message: 'Gemini a atteint sa limite temporaire. Réessayez dans un instant.',
      code: 'GEMINI_RATE_LIMITED',
    };
  }
  if (status >= 500) {
    return {
      status: 503,
      message: 'Le service Gemini est temporairement indisponible.',
      code: 'GEMINI_UNAVAILABLE',
    };
  }
  return {
    status: 502,
    message: 'Gemini n’a pas pu traiter la demande.',
    code: 'GEMINI_UPSTREAM_ERROR',
  };
}

Deno.serve(async (request) => {
  const requestId = crypto.randomUUID();
  if (request.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  if (request.method !== 'POST') {
    return jsonResponse({ error: 'Méthode non autorisée.' }, 405);
  }

  const supabaseUrl = Deno.env.get('SUPABASE_URL');
  const anonKey = Deno.env.get('SUPABASE_ANON_KEY');
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  const geminiApiKey = Deno.env.get('GEMINI_API_KEY')?.trim();
  const configuredGeminiModel = Deno.env.get('GEMINI_MODEL')?.trim();
  const geminiModel = configuredGeminiModel || 'gemini-3.5-flash-lite';

  if (!supabaseUrl || !anonKey || !serviceRoleKey) {
    const missingConfiguration = [
      !supabaseUrl && 'SUPABASE_URL',
      !anonKey && 'SUPABASE_ANON_KEY',
      !serviceRoleKey && 'SUPABASE_SERVICE_ROLE_KEY',
    ].filter(Boolean);
    console.error('tutor-chat configuration missing', {
      requestId,
      variables: missingConfiguration,
    });
    return jsonResponse({ error: 'Configuration Supabase incomplète.' }, 500);
  }
  if (!geminiApiKey) {
    console.error('tutor-chat Gemini configuration missing', {
      requestId,
      variable: 'GEMINI_API_KEY',
      model: geminiModel,
    });
    return jsonResponse(
      {
        error:
          'Configuration Gemini manquante : définissez le secret GEMINI_API_KEY dans Supabase.',
        code: 'GEMINI_API_KEY_MISSING',
        requestId,
      },
      500,
    );
  }
  if (!/^[a-zA-Z0-9.-]+$/.test(geminiModel)) {
    console.error('tutor-chat Gemini model configuration invalid', {
      requestId,
      model: geminiModel,
    });
    return jsonResponse(
      {
        error: 'La valeur GEMINI_MODEL est invalide. Utilisez un identifiant de modèle Gemini.',
        code: 'GEMINI_MODEL_INVALID',
        requestId,
      },
      500,
    );
  }

  const authHeader = request.headers.get('Authorization');
  if (!authHeader?.startsWith('Bearer ')) {
    return jsonResponse({ error: 'Authentification requise.' }, 401);
  }
  const accessToken = authHeader.slice('Bearer '.length);

  let body: TutorChatBody;
  try {
    body = await request.json();
  } catch {
    return jsonResponse({ error: 'Corps JSON invalide.' }, 400);
  }

  if (!isUuid(body.conversation_id) || !isUuid(body.student_message_id)) {
    return jsonResponse({ error: 'Identifiants de conversation invalides.' }, 400);
  }

  const authClient = createClient(supabaseUrl, anonKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: authData, error: authError } = await authClient.auth.getUser(accessToken);
  if (authError || !authData.user) {
    return jsonResponse({ error: 'Session invalide ou expirée.' }, 401);
  }
  const userId = authData.user.id;

  const serviceClient = createClient(supabaseUrl, serviceRoleKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  const { data: conversation, error: conversationError } = await serviceClient
    .from('tutor_conversations')
    .select('id, student_id')
    .eq('id', body.conversation_id)
    .maybeSingle();

  if (conversationError) {
    console.error('tutor-chat conversation lookup failed', {
      requestId,
      databaseCode: conversationError.code,
    });
    return jsonResponse(
      {
        error: 'Impossible de vérifier la conversation dans la base de données.',
        code: 'TUTOR_CONVERSATION_LOOKUP_FAILED',
        requestId,
      },
      500,
    );
  }
  if (!conversation) {
    return jsonResponse(
      {
        error: 'Conversation introuvable dans ce projet Supabase.',
        code: 'TUTOR_CONVERSATION_NOT_FOUND',
        requestId,
      },
      404,
    );
  }
  if (conversation.student_id !== userId) {
    return jsonResponse({ error: 'Accès interdit à cette conversation.' }, 403);
  }

  const { data: profile, error: profileError } = await serviceClient
    .from('profiles')
    .select('role')
    .eq('id', userId)
    .maybeSingle();
  if (profileError || !profile || profile.role !== 'student') {
    return jsonResponse({ error: 'Un profil élève est requis.' }, 403);
  }

  const { data: studentMessage, error: studentMessageError } = await serviceClient
    .from('tutor_messages')
    .select('id, conversation_id, sender, content_text')
    .eq('id', body.student_message_id)
    .eq('conversation_id', body.conversation_id)
    .eq('sender', 'student')
    .maybeSingle();
  if (studentMessageError || !studentMessage || !normalizeText(studentMessage.content_text)) {
    return jsonResponse({ error: 'Message élève introuvable.' }, 404);
  }

  const { data: existingTutorMessage } = await serviceClient
    .from('tutor_messages')
    .select(
      'id, conversation_id, sender, modality, content_text, formula_latex, sequence_number, created_at',
    )
    .eq('conversation_id', body.conversation_id)
    .eq('sender', 'tutor')
    .contains('ai_metadata', { student_message_id: body.student_message_id })
    .maybeSingle();

  if (existingTutorMessage) {
    return jsonResponse({ message: existingTutorMessage });
  }

  const [historyResult, chaptersResult, lessonsResult, exercisesResult] = await Promise.all([
    serviceClient
      .from('tutor_messages')
      .select('sender, content_text, created_at')
      .eq('conversation_id', body.conversation_id)
      .order('sequence_number', { ascending: true })
      .limit(20),
    serviceClient
      .from('chapters')
      .select('id, title, domain, summary')
      .eq('is_published', true)
      .is('archived_at', null),
    serviceClient
      .from('lessons')
      .select('chapter_id, title, content_markdown')
      .eq('is_published', true)
      .is('archived_at', null),
    serviceClient
      .from('exercises')
      .select('chapter_id, title, prompt_markdown')
      .eq('is_published', true)
      .is('archived_at', null),
  ]);

  if (historyResult.error || chaptersResult.error || lessonsResult.error || exercisesResult.error) {
    return jsonResponse({ error: 'Impossible de charger le contexte pédagogique.' }, 500);
  }

  const chapters = chaptersResult.data ?? [];
  const lessons = lessonsResult.data ?? [];
  const exercises = exercisesResult.data ?? [];
  const studentPrompt = normalizeText(studentMessage.content_text);
  const promptTokens = studentPrompt
    .toLocaleLowerCase('fr')
    .split(/[^a-z0-9à-ÿ]+/u)
    .filter(Boolean);

  function relevanceText(text: string): number {
    const normalized = text.toLocaleLowerCase('fr');
    return promptTokens.reduce(
      (score, token) => score + (token.length >= 3 && normalized.includes(token) ? 1 : 0),
      0,
    );
  }

  const relevantLessons = lessons
    .map((lesson) => ({
      lesson,
      score: relevanceText(`${lesson.title} ${lesson.content_markdown ?? ''}`),
    }))
    .sort((left, right) => right.score - left.score)
    .slice(0, 5)
    .map(({ lesson }) => ({
      title: lesson.title,
      content: normalizeText(lesson.content_markdown).slice(0, 1400),
    }));

  const relevantExercises = exercises
    .map((exercise) => ({
      exercise,
      score: relevanceText(`${exercise.title} ${exercise.prompt_markdown}`),
    }))
    .sort((left, right) => right.score - left.score)
    .slice(0, 4)
    .map(({ exercise }) => ({
      title: exercise.title,
      prompt: normalizeText(exercise.prompt_markdown).slice(0, 800),
    }));

  const curriculum = chapters
    .map((chapter) => `${chapter.title} — ${normalizeText(chapter.summary)}`)
    .slice(0, 16)
    .join('\n');

  const officialContext = [
    'Programme de référence :',
    curriculum,
    '',
    'Notions publiées potentiellement pertinentes :',
    relevantLessons.map((lesson) => `- ${lesson.title}: ${lesson.content}`).join('\n') ||
      'Aucune notion rapprochée.',
    '',
    'Exercices publiés potentiellement pertinents (sans corrigé ni solution) :',
    relevantExercises.map((exercise) => `- ${exercise.title}: ${exercise.prompt}`).join('\n') ||
      'Aucun exercice rapproché.',
  ].join('\n');

  const historyMessages = (historyResult.data ?? [])
    .map((message) => ({
      role: message.sender === 'student' ? 'user' : 'assistant',
      content: normalizeText(message.content_text),
    }))
    .filter((message) => message.content);

  const systemPrompt = `Tu es le tuteur IA de MathsPilot AI pour des élèves de troisième au Bénin.

Objectifs pédagogiques :
- Adapter ton vocabulaire au niveau 3e.
- Identifier la notion concernée.
- Expliquer progressivement.
- Préférer les indices aux réponses finales.
- Signaler clairement une erreur de raisonnement ou de calcul.
- Encourager l'élève sans être condescendant.
- Poser une petite question de vérification.
- Utiliser les ressources officielles ci-dessous exclusivement comme référence.
- Ne présente jamais une ressource absente comme officielle.
- Écris les formules mathématiques en LaTeX entre $...$ ou $$...$$.
- Ne révèle pas automatiquement la solution complète ou le corrigé d'un exercice.

Si les ressources ne permettent pas de répondre avec certitude, indique-le clairement.

${officialContext}`;

  const geminiController = new AbortController();
  const timeout = setTimeout(() => geminiController.abort(), 45000);
  let geminiResponse: Response;
  const sensitiveDiagnostics = [
    geminiApiKey,
    accessToken,
    studentPrompt,
    ...historyMessages
      .filter((message) => message.role === 'user')
      .map((message) => message.content),
  ];
  try {
    geminiResponse = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(geminiModel)}:generateContent`,
      {
        method: 'POST',
        signal: geminiController.signal,
        headers: {
          'x-goog-api-key': geminiApiKey,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          systemInstruction: {
            parts: [{ text: systemPrompt }],
          },
          contents: historyMessages.slice(-16).map((message) => ({
            role: message.role === 'user' ? 'user' : 'model',
            parts: [{ text: message.content }],
          })),
          generationConfig: {
            temperature: 0.3,
            maxOutputTokens: 1000,
          },
        }),
      },
    );
  } catch (error) {
    const timedOut = error instanceof DOMException && error.name === 'AbortError';
    console.error('tutor-chat Gemini request failed', {
      requestId,
      model: geminiModel,
      modelSource: configuredGeminiModel ? 'environment' : 'default',
      reason: timedOut ? 'timeout' : 'network_error',
    });
    return jsonResponse(
      {
        error: timedOut
          ? 'Le fournisseur IA a dépassé le délai autorisé.'
          : 'Impossible de joindre le fournisseur IA.',
        code: timedOut ? 'GEMINI_TIMEOUT' : 'GEMINI_NETWORK_ERROR',
        requestId,
      },
      timedOut ? 504 : 502,
    );
  } finally {
    clearTimeout(timeout);
  }

  if (!geminiResponse.ok) {
    let providerResponseBody = '';
    let providerBodyReadFailed = false;
    try {
      providerResponseBody = await geminiResponse.text();
    } catch {
      providerBodyReadFailed = true;
    }

    let providerPayload: Record<string, unknown> | null = null;
    try {
      providerPayload = getRecord(JSON.parse(providerResponseBody));
    } catch {
      providerPayload = null;
    }
    const providerError = getRecord(providerPayload?.error);
    const providerMessage =
      typeof providerError?.message === 'string' ? providerError.message : providerResponseBody;
    const diagnostic = sanitizeDiagnostic(providerMessage, [
      ...sensitiveDiagnostics,
      systemPrompt,
      officialContext,
    ]);
    const mappedError = providerErrorResponse(geminiResponse.status);
    console.error('tutor-chat Gemini returned an error', {
      requestId,
      model: geminiModel,
      modelSource: configuredGeminiModel ? 'environment' : 'default',
      providerHttpStatus: geminiResponse.status,
      providerStatus: providerError?.status,
      providerCode: providerError?.code,
      responseBodyReadFailed: providerBodyReadFailed,
      diagnostic,
      mappedCode: mappedError.code,
    });
    return jsonResponse(
      { error: mappedError.message, code: mappedError.code, requestId },
      mappedError.status,
    );
  }

  let geminiData: unknown;
  try {
    geminiData = await geminiResponse.json();
  } catch {
    console.error('tutor-chat Gemini response was not valid JSON', {
      requestId,
      model: geminiModel,
    });
    return jsonResponse(
      {
        error: 'Gemini a retourné une réponse illisible.',
        code: 'GEMINI_INVALID_RESPONSE',
        requestId,
      },
      502,
    );
  }
  const geminiPayload = getRecord(geminiData);
  const firstCandidate = getRecord(
    geminiPayload?.candidates instanceof Array ? geminiPayload.candidates[0] : null,
  );
  const candidateContent = getRecord(firstCandidate?.content);
  const candidateParts = candidateContent?.parts instanceof Array ? candidateContent.parts : [];
  const answer = normalizeText(
    candidateParts
      .map((part: unknown) => getRecord(part)?.text)
      .filter((text): text is string => typeof text === 'string')
      .join(''),
  );
  if (!answer) {
    const promptFeedback = getRecord(geminiPayload?.promptFeedback);
    const blockReason =
      typeof promptFeedback?.blockReason === 'string' ? promptFeedback.blockReason : undefined;
    const finishReason =
      typeof firstCandidate?.finishReason === 'string' ? firstCandidate.finishReason : undefined;
    console.error('tutor-chat Gemini returned no text', {
      requestId,
      model: geminiModel,
      blockReason,
      finishReason,
    });
    return jsonResponse(
      {
        error: blockReason
          ? 'Gemini a bloqué cette demande. Reformulez votre question.'
          : 'Gemini n’a produit aucune réponse textuelle.',
        code: blockReason ? 'GEMINI_PROMPT_BLOCKED' : 'GEMINI_EMPTY_RESPONSE',
        requestId,
      },
      blockReason ? 422 : 502,
    );
  }

  const { data: savedRows, error: saveError } = await serviceClient.rpc(
    'append_tutor_assistant_message',
    {
      p_conversation_id: body.conversation_id,
      p_user_id: userId,
      p_student_message_id: body.student_message_id,
      p_content_text: answer,
    },
  );
  if (saveError) {
    console.error('tutor-chat response persistence failed', {
      requestId,
      databaseCode: saveError.code,
    });
    return jsonResponse(
      {
        error: 'Réponse générée, mais sa sauvegarde a échoué.',
        code: 'TUTOR_RESPONSE_SAVE_FAILED',
        requestId,
      },
      500,
    );
  }
  const savedMessage = savedRows?.[0];
  if (!savedMessage) {
    console.error('tutor-chat response persistence returned no row', { requestId });
    return jsonResponse(
      {
        error: 'La sauvegarde de la réponse n’a retourné aucun message.',
        code: 'TUTOR_RESPONSE_SAVE_EMPTY',
        requestId,
      },
      500,
    );
  }

  return jsonResponse({ message: savedMessage });
});
