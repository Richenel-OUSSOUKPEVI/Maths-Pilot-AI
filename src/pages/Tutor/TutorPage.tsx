import { useEffect, useRef, useState, type FormEvent } from 'react';
import { AlertCircle, LoaderCircle, MessageSquarePlus, Send } from 'lucide-react';
import { useLocation } from 'react-router-dom';
import { ChatBubble } from '../../components/common/ChatBubble';
import { Badge } from '../../components/ui/Badge';
import { Button, LinkButton } from '../../components/ui/Button';
import { Card } from '../../components/ui/Card';
import { useAuth } from '../../contexts/AuthContext';
import {
  QUICK_PROMPT_CHIPS,
  SIDEBAR_EXAMPLES,
  TUTOR_GUIDE_STEPS,
  appendTutorStudentMessage,
  createTutorConversation,
  generateTutorResponse,
  getTutorConversations,
  getTutorMessages,
  type TutorConversation,
  type TutorHistoryMessage,
} from '../../features/voice-tutor';

interface TutorLocationState {
  initialPrompt?: string;
}

function getErrorMessage(error: unknown): string {
  return error instanceof Error ? error.message : 'Une erreur inattendue est survenue.';
}

function formatActivityDate(value: string): string {
  return new Intl.DateTimeFormat('fr-FR', {
    dateStyle: 'short',
    timeStyle: 'short',
  }).format(new Date(value));
}

function getMessageText(message: TutorHistoryMessage): string {
  if (message.content_text) return message.content_text;
  if (message.audio_url) return 'Message vocal sauvegardé.';
  if (message.attachment_url) return 'Pièce jointe sauvegardée.';
  return 'Message sans contenu textuel.';
}

export function TutorPage() {
  const { user, loading: authLoading } = useAuth();
  const location = useLocation();
  const locationState = location.state as TutorLocationState | null;
  const initialPrompt = locationState?.initialPrompt ?? '';
  const startFreshFromPrompt = useRef(false);
  const [conversations, setConversations] = useState<TutorConversation[]>([]);
  const [selectedConversationId, setSelectedConversationId] = useState<string | null>(null);
  const [messages, setMessages] = useState<TutorHistoryMessage[]>([]);
  const [historyLoading, setHistoryLoading] = useState(true);
  const [messagesLoading, setMessagesLoading] = useState(false);
  const [creatingConversation, setCreatingConversation] = useState(false);
  const [sending, setSending] = useState(false);
  const [generating, setGenerating] = useState(false);
  const [historyError, setHistoryError] = useState<string | null>(null);
  const [messagesError, setMessagesError] = useState<string | null>(null);
  const [actionError, setActionError] = useState<string | null>(null);
  const [input, setInput] = useState('');
  const [historyReloadKey, setHistoryReloadKey] = useState(0);
  const [messagesReloadKey, setMessagesReloadKey] = useState(0);
  const [pendingTutorRequest, setPendingTutorRequest] = useState<{
    conversationId: string;
    studentMessageId: string;
  } | null>(null);
  const messagesEndRef = useRef<HTMLDivElement>(null);
  const studentId = user?.id ?? null;

  useEffect(() => {
    if (!initialPrompt) return;
    startFreshFromPrompt.current = true;
    setSelectedConversationId(null);
    setInput(initialPrompt);
  }, [initialPrompt]);

  useEffect(() => {
    if (authLoading) return;

    if (!studentId) {
      setConversations([]);
      setSelectedConversationId(null);
      setHistoryError(null);
      setHistoryLoading(false);
      return;
    }

    let active = true;
    setHistoryLoading(true);
    setHistoryError(null);

    getTutorConversations(studentId)
      .then((rows) => {
        if (!active) return;
        setConversations(rows);
        if (startFreshFromPrompt.current) {
          startFreshFromPrompt.current = false;
          setSelectedConversationId(null);
        } else {
          setSelectedConversationId((currentId) =>
            rows.some((conversation) => conversation.id === currentId)
              ? currentId
              : (rows[0]?.id ?? null),
          );
        }
      })
      .catch((error: unknown) => {
        if (!active) return;
        setConversations([]);
        setSelectedConversationId(null);
        setHistoryError(getErrorMessage(error));
      })
      .finally(() => {
        if (active) setHistoryLoading(false);
      });

    return () => {
      active = false;
    };
  }, [authLoading, historyReloadKey, studentId]);

  const selectedConversation =
    conversations.find(
      (conversation) =>
        conversation.id === selectedConversationId && conversation.student_id === studentId,
    ) ?? null;

  useEffect(() => {
    if (!selectedConversationId || !studentId) {
      setMessages([]);
      setMessagesError(null);
      setMessagesLoading(false);
      return;
    }

    let active = true;
    setMessages([]);
    setMessagesLoading(true);
    setMessagesError(null);

    getTutorMessages(selectedConversationId)
      .then((rows) => {
        if (active) setMessages(rows);
      })
      .catch((error: unknown) => {
        if (!active) return;
        setMessages([]);
        setMessagesError(getErrorMessage(error));
      })
      .finally(() => {
        if (active) setMessagesLoading(false);
      });

    return () => {
      active = false;
    };
  }, [messagesReloadKey, selectedConversationId, studentId]);

  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages]);

  const handleStartConversation = async () => {
    if (!studentId) return;

    setCreatingConversation(true);
    setActionError(null);
    try {
      const conversation = await createTutorConversation(studentId);
      setConversations((current) => [conversation, ...current]);
      startFreshFromPrompt.current = false;
      setSelectedConversationId(conversation.id);
      setInput('');
    } catch (error: unknown) {
      setActionError(getErrorMessage(error));
    } finally {
      setCreatingConversation(false);
    }
  };

  const handleSelectConversation = (conversationId: string) => {
    startFreshFromPrompt.current = false;
    setActionError(null);
    setSelectedConversationId(conversationId);
  };

  const handleSubmit = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    const content = input.trim();
    if (!studentId || !content || sending || generating || creatingConversation || messagesLoading)
      return;

    setSending(true);
    setActionError(null);
    setPendingTutorRequest(null);

    let newlyCreatedConversationId: string | null = null;
    try {
      let conversation = selectedConversation;
      if (!conversation) {
        const createdConversation = await createTutorConversation(studentId);
        conversation = createdConversation;
        newlyCreatedConversationId = createdConversation.id;
        setConversations((current) => [createdConversation, ...current]);
        startFreshFromPrompt.current = false;
      }

      const conversationId = conversation.id;
      const savedMessage = await appendTutorStudentMessage(conversationId, content);
      setSelectedConversationId(conversationId);
      setMessages((current) => [...current, savedMessage]);
      setConversations((current) =>
        current
          .map((item) =>
            item.id === conversationId
              ? {
                  ...item,
                  title: item.title === 'Nouvelle discussion' ? content.slice(0, 80) : item.title,
                  last_message_at: savedMessage.created_at,
                }
              : item,
          )
          .sort(
            (left, right) =>
              new Date(right.last_message_at).getTime() - new Date(left.last_message_at).getTime(),
          ),
      );
      setInput('');
      setSending(false);
      setGenerating(true);

      try {
        const tutorMessage = await generateTutorResponse(conversationId, savedMessage.id);
        setMessages((current) => {
          if (current.some((message) => message.id === tutorMessage.id)) return current;
          return [...current, tutorMessage];
        });
        setConversations((current) =>
          current
            .map((item) =>
              item.id === conversationId
                ? {
                    ...item,
                    last_message_at: tutorMessage.created_at,
                  }
                : item,
            )
            .sort(
              (left, right) =>
                new Date(right.last_message_at).getTime() -
                new Date(left.last_message_at).getTime(),
            ),
        );
        setPendingTutorRequest(null);
      } catch (error: unknown) {
        setPendingTutorRequest({
          conversationId,
          studentMessageId: savedMessage.id,
        });
        setActionError(getErrorMessage(error));
      } finally {
        setGenerating(false);
      }
    } catch (error: unknown) {
      if (newlyCreatedConversationId) {
        setSelectedConversationId(newlyCreatedConversationId);
      }
      setActionError(getErrorMessage(error));
      setSending(false);
    }
  };

  const handleRetryTutorResponse = async () => {
    if (!pendingTutorRequest || generating) return;

    setGenerating(true);
    setActionError(null);
    try {
      const tutorMessage = await generateTutorResponse(
        pendingTutorRequest.conversationId,
        pendingTutorRequest.studentMessageId,
      );
      setMessages((current) => {
        if (current.some((message) => message.id === tutorMessage.id)) return current;
        return [...current, tutorMessage];
      });
      setPendingTutorRequest(null);
    } catch (error: unknown) {
      setActionError(getErrorMessage(error));
    } finally {
      setGenerating(false);
    }
  };

  const retryHistory = () => setHistoryReloadKey((current) => current + 1);

  return (
    <div className="mx-auto max-w-7xl space-y-6 px-4 py-6 sm:px-6 lg:px-8">
      <header className="flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <div className="mb-2 flex items-center gap-2">
            <h1 className="text-2xl font-bold text-ink sm:text-3xl">Tuteur IA</h1>
            <Badge variant="soft">Historique activé</Badge>
          </div>
          <p className="max-w-2xl text-sm leading-relaxed text-muted">
            Retrouve tes échanges et reprends une conversation à tout moment.
          </p>
        </div>
        <Button
          type="button"
          variant="outline"
          onClick={() => void handleStartConversation()}
          disabled={!studentId || creatingConversation || sending || generating}
        >
          {creatingConversation ? (
            <LoaderCircle className="h-4 w-4 animate-spin" aria-hidden="true" />
          ) : (
            <MessageSquarePlus className="h-4 w-4" aria-hidden="true" />
          )}
          Nouvelle conversation
        </Button>
      </header>

      <div className="grid gap-6 lg:grid-cols-[minmax(0,1fr)_20rem]">
        <Card className="flex min-h-[34rem] flex-col gap-4 p-4 sm:p-6">
          <div className="flex items-center justify-between gap-3 border-b border-slate-100 pb-3">
            <div className="min-w-0">
              <h2 className="truncate font-semibold text-ink">
                {selectedConversation?.title ?? 'Nouvelle discussion'}
              </h2>
              <p className="text-xs text-muted">
                {selectedConversation
                  ? 'Conversation sauvegardée'
                  : 'Commence une nouvelle conversation'}
              </p>
            </div>
            <Badge variant="neutral">Texte</Badge>
          </div>

          <div
            className="flex-1 space-y-4 overflow-y-auto py-2"
            aria-live="polite"
            aria-busy={historyLoading || messagesLoading}
          >
            {historyLoading ? (
              <div className="flex min-h-56 items-center justify-center gap-2 text-sm text-muted">
                <LoaderCircle className="h-5 w-5 animate-spin" aria-hidden="true" />
                Chargement de ton historique…
              </div>
            ) : historyError ? (
              <div className="mx-auto flex max-w-lg flex-col items-center gap-3 py-12 text-center">
                <AlertCircle className="h-7 w-7 text-rose-600" aria-hidden="true" />
                <p className="text-sm text-rose-700" role="alert">
                  {historyError}
                </p>
                <Button type="button" variant="outline" onClick={retryHistory}>
                  Réessayer
                </Button>
              </div>
            ) : !studentId ? (
              <div className="mx-auto max-w-md py-12 text-center">
                <p className="text-sm text-muted">Connecte-toi pour consulter ton historique.</p>
                <LinkButton to="/connexion" className="mt-4">
                  Se connecter
                </LinkButton>
              </div>
            ) : messagesLoading ? (
              <div className="flex min-h-56 items-center justify-center gap-2 text-sm text-muted">
                <LoaderCircle className="h-5 w-5 animate-spin" aria-hidden="true" />
                Chargement de la conversation…
              </div>
            ) : messagesError ? (
              <div className="mx-auto flex max-w-lg flex-col items-center gap-3 py-12 text-center">
                <AlertCircle className="h-7 w-7 text-rose-600" aria-hidden="true" />
                <p className="text-sm text-rose-700" role="alert">
                  {messagesError}
                </p>
                <Button
                  type="button"
                  variant="outline"
                  onClick={() => setMessagesReloadKey((current) => current + 1)}
                >
                  Réessayer
                </Button>
              </div>
            ) : messages.length > 0 ? (
              messages.map((message) =>
                message.sender === 'system' ? (
                  <p key={message.id} className="text-center text-xs text-muted">
                    {getMessageText(message)}
                  </p>
                ) : (
                  <ChatBubble
                    key={message.id}
                    sender={message.sender === 'student' ? 'user' : 'tutor'}
                    text={getMessageText(message)}
                    formula={message.formula_latex ?? undefined}
                  />
                ),
              )
            ) : (
              <div className="mx-auto flex min-h-56 max-w-md flex-col items-center justify-center gap-3 text-center">
                <div className="rounded-full bg-brand-50 p-3 text-brand-700">
                  <MessageSquarePlus className="h-6 w-6" aria-hidden="true" />
                </div>
                <p className="font-semibold text-ink">
                  {selectedConversation
                    ? 'Cette conversation est encore vide.'
                    : 'Aucune conversation sélectionnée.'}
                </p>
                <p className="text-sm leading-relaxed text-muted">
                  Écris ta question ci-dessous ; elle sera conservée dans ton historique.
                </p>
              </div>
            )}
            {generating && (
              <div className="flex items-center gap-2 rounded-lg bg-brand-50 px-3 py-2 text-sm text-brand-700">
                <LoaderCircle className="h-4 w-4 animate-spin" aria-hidden="true" />
                Le tuteur rédige une réponse…
              </div>
            )}
            <div ref={messagesEndRef} />
          </div>

          {actionError && (
            <div className="flex flex-col gap-2 rounded-lg border border-rose-200 bg-rose-50 px-3 py-2.5 sm:flex-row sm:items-center sm:justify-between">
              <p className="text-sm text-rose-700" role="alert">
                {actionError}
              </p>
              {pendingTutorRequest && (
                <Button
                  type="button"
                  variant="outline"
                  className="min-h-9 shrink-0 px-3 py-1.5 text-xs"
                  onClick={() => void handleRetryTutorResponse()}
                  disabled={generating}
                >
                  Réessayer
                </Button>
              )}
            </div>
          )}

          <form onSubmit={(event) => void handleSubmit(event)} className="flex items-end gap-2">
            <label className="sr-only" htmlFor="tutor-message">
              Ton message
            </label>
            <textarea
              id="tutor-message"
              value={input}
              onChange={(event) => setInput(event.target.value)}
              onKeyDown={(event) => {
                if (event.key === 'Enter' && !event.shiftKey) {
                  event.preventDefault();
                  event.currentTarget.form?.requestSubmit();
                }
              }}
              placeholder="Écris ta question de mathématiques…"
              rows={2}
              maxLength={4000}
              className="min-h-[2.75rem] flex-1 resize-y rounded-lg border border-slate-300 px-3 py-2.5 text-sm text-ink outline-none transition placeholder:text-slate-400 focus:border-brand-600 focus:ring-2 focus:ring-brand-600/20"
              disabled={
                !studentId ||
                sending ||
                generating ||
                creatingConversation ||
                historyLoading ||
                messagesLoading
              }
            />
            <Button
              type="submit"
              className="shrink-0 px-3 sm:px-4"
              disabled={
                !studentId ||
                !input.trim() ||
                sending ||
                generating ||
                creatingConversation ||
                historyLoading ||
                messagesLoading
              }
              aria-label="Enregistrer le message"
            >
              {sending || generating ? (
                <LoaderCircle className="h-4 w-4 animate-spin" aria-hidden="true" />
              ) : (
                <Send className="h-4 w-4" aria-hidden="true" />
              )}
              <span className="hidden sm:inline">
                {sending ? 'Envoi…' : generating ? 'Génération…' : 'Envoyer'}
              </span>
            </Button>
          </form>
          <p className="-mt-2 text-xs text-muted">
            Entrée pour envoyer · Maj + Entrée pour aller à la ligne
          </p>
        </Card>

        <aside className="space-y-5">
          <Card className="p-4 sm:p-5">
            <div className="mb-3 flex items-center justify-between gap-2">
              <h2 className="font-semibold text-ink">Historique</h2>
              <Button
                type="button"
                variant="soft"
                className="min-h-9 px-3 py-1.5 text-xs"
                onClick={() => void handleStartConversation()}
                disabled={!studentId || creatingConversation || sending || generating}
              >
                <MessageSquarePlus className="h-4 w-4" aria-hidden="true" />
                Nouveau
              </Button>
            </div>

            {historyLoading ? (
              <p className="flex items-center gap-2 py-5 text-sm text-muted">
                <LoaderCircle className="h-4 w-4 animate-spin" aria-hidden="true" />
                Chargement…
              </p>
            ) : historyError ? (
              <div className="space-y-2 py-2">
                <p className="text-sm text-rose-700" role="alert">
                  {historyError}
                </p>
                <Button type="button" variant="outline" className="w-full" onClick={retryHistory}>
                  Réessayer
                </Button>
              </div>
            ) : conversations.length === 0 ? (
              <p className="py-3 text-sm leading-relaxed text-muted">
                Aucune conversation pour le moment. Démarre-en une pour conserver tes échanges.
              </p>
            ) : (
              <ul className="max-h-[26rem] space-y-1 overflow-y-auto">
                {conversations.map((conversation) => (
                  <li key={conversation.id}>
                    <button
                      type="button"
                      onClick={() => handleSelectConversation(conversation.id)}
                      disabled={sending || generating || creatingConversation}
                      aria-current={selectedConversationId === conversation.id ? 'true' : undefined}
                      className={`w-full rounded-lg px-3 py-2.5 text-left transition hover:bg-brand-50 focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-600 ${
                        selectedConversationId === conversation.id
                          ? 'bg-brand-50 ring-1 ring-brand-200'
                          : ''
                      }`}
                    >
                      <span className="block truncate text-sm font-medium text-ink">
                        {conversation.title}
                      </span>
                      <span className="mt-1 block text-xs text-muted">
                        {formatActivityDate(conversation.last_message_at)}
                      </span>
                    </button>
                  </li>
                ))}
              </ul>
            )}
          </Card>

          <Card className="p-4 sm:p-5">
            <h2 className="mb-3 font-semibold text-ink">Exemples de questions</h2>
            <div className="space-y-2">
              {SIDEBAR_EXAMPLES.map((example) => (
                <button
                  key={example}
                  type="button"
                  onClick={() => setInput(example)}
                  className="block w-full rounded-lg bg-surface-subtle px-3 py-2 text-left text-sm text-ink transition hover:bg-brand-50"
                >
                  {example}
                </button>
              ))}
            </div>
            <div className="mt-4 flex flex-wrap gap-2">
              {QUICK_PROMPT_CHIPS.map((prompt) => (
                <button
                  key={prompt}
                  type="button"
                  onClick={() => setInput(prompt)}
                  className="rounded-full border border-slate-200 px-3 py-1.5 text-xs font-medium text-muted transition hover:border-brand-300 hover:text-brand-700"
                >
                  {prompt}
                </button>
              ))}
            </div>
          </Card>

          <Card className="p-4 sm:p-5">
            <h2 className="mb-4 font-semibold text-ink">Comment ça marche</h2>
            <ol className="space-y-4">
              {TUTOR_GUIDE_STEPS.map((step) => (
                <li key={step.number} className="flex gap-3">
                  <span className="flex h-7 w-7 shrink-0 items-center justify-center rounded-full bg-brand-100 text-xs font-bold text-brand-700">
                    {step.number}
                  </span>
                  <div>
                    <p className="text-sm font-semibold text-ink">{step.title}</p>
                    <p className="mt-0.5 text-xs leading-relaxed text-muted">{step.text}</p>
                  </div>
                </li>
              ))}
            </ol>
          </Card>
        </aside>
      </div>
    </div>
  );
}
