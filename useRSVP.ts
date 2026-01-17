import { useState, useEffect, useCallback, useRef, useMemo } from "react";

interface RSVPHookProps {
  text: string;
  wpm: number;
  isPlaying: boolean;
  onComplete?: () => void;
}

export const useRSVP = ({ text, wpm, isPlaying, onComplete }: RSVPHookProps) => {
  const [index, setIndex] = useState(0);
  const wordsRef = useRef<string[]>([]);
  const timerRef = useRef<ReturnType<typeof setTimeout> | null>(null);

  useEffect(() => {
    const cleaned = text.trim();
    wordsRef.current = cleaned.length
      ? cleaned.split(/\s+/).filter(Boolean)
      : [];
    setIndex(0);
  }, [text]);

  const totalWords = wordsRef.current.length;
  const currentWord = wordsRef.current[index] || "";

  const ended = useMemo(() => {
    return totalWords > 0 && index >= totalWords - 1;
  }, [index, totalWords]);

  const processTick = useCallback(() => {
    setIndex((prev) => {
      const next = prev + 1;
      if (next >= wordsRef.current.length) return prev;
      return next;
    });
  }, []);

  useEffect(() => {
    if (timerRef.current) {
      clearTimeout(timerRef.current);
      timerRef.current = null;
    }

    if (!isPlaying) return;
    if (totalWords === 0) return;

    if (ended) {
      onComplete?.();
      return;
    }

    const safeWpm = Math.max(60, wpm);
    let delay = 60000 / safeWpm;

    if (currentWord.length > 8) delay *= 1.2;
    if (/[,.!?;:)\]"'”’]+$/.test(currentWord)) delay *= 2.0;

    timerRef.current = setTimeout(() => {
      processTick();
    }, delay);

    return () => {
      if (timerRef.current) clearTimeout(timerRef.current);
    };
  }, [isPlaying, wpm, currentWord, ended, totalWords, processTick, onComplete]);

  const progress =
    totalWords <= 1 ? 1 : index / (totalWords - 1);

  return {
    currentWord,
    words: wordsRef.current,
    index,
    setIndex,
    progress,
    totalWords,
    ended,
  };
};
