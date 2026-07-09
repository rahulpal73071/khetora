import { en } from './en';
import { hi } from './hi';
import { pa } from './pa';
import { hry } from './hry';
import { LanguageCode, Translation, LANGUAGE_LABELS } from './types';

export const translations: Record<LanguageCode, Translation> = {
  en,
  hi,
  pa,
  hry,
};

export { LANGUAGE_LABELS };
export type { LanguageCode, Translation };
