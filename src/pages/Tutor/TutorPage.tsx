import { useEffect, useRef, useState, type FormEvent } from 'react';
import { useLocation } from 'react-router-dom';
import { Camera, Mic, Send, RotateCcw } from 'lucide-react';
import { Badge } from '../../components/ui/Badge';
import { Button, LinkButton } from '../../components/ui/Button';
import { Card } from '../../components/ui/Card';
import { ChatBubble } from '../../components/common/ChatBubble';
import {
  INITIAL_TUTOR_MESSAGES,
  QUICK_PROMPT_CHIPS,
  SIDEBAR_EXAMPLES,
  TUTOR_GUIDE_STEPS,
  buildDemoTutorReply,
  type TutorMessage,
} from '../../features/voice-tutor';

interface TutorLocationState {
  initialPrompt?: string;
}

/** Interface du tuteur IA Sprint 2 avec conversation de démonstration interactive. */
export function TutorPage() {
  const location = useLocation();
  const [messages, setMessages] = useState<TutorMessage[]>(INITIAL_TUTOR_MESSAGES);
  const [input, setInput] = useState('');
  const threadEndRef = useRef<HTMLDivElement | null>(null);

  useEffect(() => {
    const state = location.state as TutorLocationState | null;
    if (state?.initialPrompt) {
      setInput(state.initialPrompt);
    }
  }, [location.state]);

  useEffect(() => {
    threadEndRef.current?.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
  }, [messages]);

  const sendMessage = (rawText: string) => {
    const trimmed = rawText.trim();
    if (!trimmed) return;

    const userMsg: TutorMessage = {
      id: `user-${Date.now()}`,
      sender: 'user',
      text: trimmed,
    };
    const replyMsg = buildDemoTutorReply(trimmed);
    setMessages((prev) => [...prev, userMsg, replyMsg]);
    setInput('');
  };

  const handleSubmit = (e: FormEvent) => {
    e.preventDefault();
    sendMessage(input);
  };

  return (
    <div className="mx-auto max-w-6xl px-4 py-8 sm:py-10">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="font-display text-3xl font-bold tracking-tight text-ink sm:text-4xl">
            Tuteur IA
          </h1>
          <p className="mt-1 text-sm text-muted sm:text-base">
            Pose ta question de mathématiques et suis le raisonnement pas à pas.
          </p>
        </div>
        <Button type="button" variant="outline" onClick={() => setMessages(INITIAL_TUTOR_MESSAGES)}>
          <RotateCcw size={16} /> Réinitialiser la démo
        </Button>
      </div>

      <div className="mt-6 grid gap-6 lg:grid-cols-3">
        {/* Colonne principale : conversation */}
        <Card
          variant="highlight"
          className="flex flex-col justify-between p-4 sm:p-6 lg:col-span-2"
        >
          <div>
            {/* En-tête du tuteur */}
            <div className="flex flex-wrap items-center justify-between gap-2 border-b border-brand-200/80 pb-4">
              <div>
                <p className="font-display text-base font-bold text-ink">Ton tuteur MathsPilot</p>
                <p className="text-xs text-muted">
                  En ligne · il répond en guidant ton raisonnement
                </p>
              </div>
              <Badge variant="soft">Prototype Sprint 2</Badge>
            </div>

            {/* Fil de messages */}
            <div className="mt-4 max-h-[420px] space-y-3 overflow-y-auto pr-1">
              <div className="text-center">
                <span className="rounded-full bg-white px-3 py-1 text-xs font-semibold text-muted">
                  Aujourd&apos;hui
                </span>
              </div>

              {messages.map((msg) => (
                <ChatBubble
                  key={msg.id}
                  sender={msg.sender}
                  text={msg.text}
                  formula={msg.formula}
                />
              ))}
              <div ref={threadEndRef} />
            </div>
          </div>

          {/* Zone de saisie + chips */}
          <div className="mt-5 border-t border-brand-200/80 pt-4">
            <div className="mb-3 flex flex-wrap gap-2">
              {QUICK_PROMPT_CHIPS.map((chip) => (
                <button
                  key={chip}
                  type="button"
                  onClick={() => sendMessage(chip)}
                  className="rounded-full border border-brand-200 bg-white px-3 py-1.5 text-xs font-semibold text-brand-700 transition hover:bg-brand-100"
                >
                  {chip}
                </button>
              ))}
            </div>

            <form onSubmit={handleSubmit} className="flex flex-col gap-2 sm:flex-row">
              <input
                type="text"
                value={input}
                onChange={(e) => setInput(e.target.value)}
                placeholder="Écris ta question ou ton calcul…"
                aria-label="Écris ta question ou ton calcul"
                className="h-11 flex-1 rounded-lg border border-slate-200 bg-white px-4 text-sm text-ink placeholder:text-slate-400 focus:border-brand-600 focus:outline-none focus:ring-2 focus:ring-brand-600/20"
              />
              <Button type="submit" disabled={!input.trim()} className="shrink-0">
                <Send size={16} /> Envoyer
              </Button>
            </form>

            <div className="mt-3 flex flex-wrap items-center gap-2">
              <Badge variant="neutral">
                <Mic size={13} /> Mode vocal · bientôt
              </Badge>
              <Badge variant="neutral">
                <Camera size={13} /> Mode hybride (photo) · bientôt
              </Badge>
            </div>

            <p className="mt-3 text-xs text-muted">
              Sprint 2 : interface de démonstration. Les réponses sont simulées localement — le
              véritable moteur IA arrive au sprint suivant, et aucune saisie n&apos;est envoyée ni
              conservée.
            </p>
          </div>
        </Card>

        {/* Barre latérale droite */}
        <div className="flex flex-col gap-6">
          <Card variant="highlight">
            <h2 className="font-display text-base font-bold text-ink">
              Comment le tuteur t&apos;aide
            </h2>
            <div className="mt-4 space-y-4">
              {TUTOR_GUIDE_STEPS.map((step) => (
                <div key={step.number} className="flex items-start gap-3">
                  <span className="flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-brand-600 font-display text-xs font-bold text-white">
                    {step.number}
                  </span>
                  <div>
                    <p className="text-sm font-semibold text-ink">{step.title}</p>
                    <p className="text-xs text-muted">{step.text}</p>
                  </div>
                </div>
              ))}
            </div>
          </Card>

          <Card>
            <h2 className="font-display text-base font-bold text-ink">Exemples à essayer</h2>
            <div className="mt-3 flex flex-col gap-2">
              {SIDEBAR_EXAMPLES.map((example) => (
                <button
                  key={example}
                  type="button"
                  onClick={() => sendMessage(example)}
                  className="rounded-lg border border-slate-200 bg-white px-3 py-2 text-left text-xs font-medium text-ink transition hover:border-brand-600 hover:bg-brand-50"
                >
                  {example}
                </button>
              ))}
            </div>
          </Card>

          <Card>
            <h2 className="font-display text-base font-bold text-ink">Ton objectif du jour</h2>
            <p className="mt-1 text-sm text-muted">
              15 min pour terminer « Équations du premier degré » et réussir le quiz.
            </p>
            <LinkButton to="/apprendre" variant="outline" className="mt-4 w-full">
              Aller à l&apos;apprentissage
            </LinkButton>
          </Card>
        </div>
      </div>
    </div>
  );
}
