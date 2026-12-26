import { MathText } from './MathText';

export interface ChatBubbleProps {
  sender: 'user' | 'tutor';
  text: string;
  formula?: string;
}

/** Bulle de dialogue réutilisable pour l'aperçu et la page Tuteur IA. */
export function ChatBubble({ sender, text, formula }: ChatBubbleProps) {
  if (sender === 'user') {
    return (
      <div className="flex justify-end">
        <div className="max-w-[85%] rounded-2xl rounded-br-sm bg-brand-600 px-4 py-2.5 text-sm font-medium text-white shadow-sm">
          {text}
        </div>
      </div>
    );
  }

  return (
    <div className="flex justify-start">
      <div className="max-w-[90%] rounded-2xl rounded-bl-sm border border-slate-200 bg-white px-4 py-3 text-sm leading-relaxed text-ink">
        <p>
          <MathText text={text} />
        </p>
        {formula && (
          <div className="mt-2.5 rounded-lg bg-brand-50 px-3 py-2 text-xs font-semibold text-brand-700 sm:text-sm">
            <MathText text={formula} />
          </div>
        )}
      </div>
    </div>
  );
}
