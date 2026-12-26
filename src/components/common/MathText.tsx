import katex from 'katex';
import 'katex/dist/katex.min.css';

interface MathTextProps {
  text: string;
  className?: string;
}

type Segment =
  | { kind: 'text'; value: string }
  | { kind: 'inline'; value: string }
  | { kind: 'block'; value: string };

const MATH_TOKEN_REGEX = /(\$\$[\s\S]+?\$\$|\$(?:\\.|[^$\n])+?\$)/g;

function splitMathSegments(input: string): Segment[] {
  const segments: Segment[] = [];
  let lastIndex = 0;

  for (const match of input.matchAll(MATH_TOKEN_REGEX)) {
    const index = match.index ?? 0;
    if (index > lastIndex) {
      segments.push({ kind: 'text', value: input.slice(lastIndex, index) });
    }

    const token = match[0];
    if (token.startsWith('$$') && token.endsWith('$$')) {
      segments.push({ kind: 'block', value: token.slice(2, -2).trim() });
    } else {
      segments.push({ kind: 'inline', value: token.slice(1, -1).trim() });
    }

    lastIndex = index + token.length;
  }

  if (lastIndex < input.length) {
    segments.push({ kind: 'text', value: input.slice(lastIndex) });
  }

  return segments;
}

function renderKatexHtml(expression: string, displayMode: boolean): string {
  return katex.renderToString(expression, {
    displayMode,
    throwOnError: false,
    strict: false,
  });
}

/** Affiche du texte français avec rendu KaTeX pour les formules $...$ et $$...$$. */
export function MathText({ text, className = '' }: MathTextProps) {
  const segments = splitMathSegments(text);

  return (
    <span className={className}>
      {segments.map((segment, index) => {
        if (segment.kind === 'text') {
          return <span key={index}>{segment.value}</span>;
        }

        if (segment.kind === 'block') {
          return (
            <span
              key={index}
              className="my-2 block overflow-x-auto py-1 text-center"
              dangerouslySetInnerHTML={{ __html: renderKatexHtml(segment.value, true) }}
            />
          );
        }

        return (
          <span
            key={index}
            className="inline-block align-baseline"
            dangerouslySetInnerHTML={{ __html: renderKatexHtml(segment.value, false) }}
          />
        );
      })}
    </span>
  );
}
