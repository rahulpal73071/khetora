export type StatItem = {
  value: string;
  label: string;
};

export type FeatureItem = {
  title: string;
  description: string;
};

export type VillageItem = {
  name: string;
  tagline: string;
  description: string;
};

export type SourceItem = {
  label: string;
  source: string;
};

export type FounderItem = {
  name: string;
  role: string;
  credential: string;
};

export type Translation = {
  meta: {
    title: string;
    description: string;
  };
  nav: {
    appDemo: string;
    features: string;
    about: string;
    villages: string;
    phases: string;
    howItWorks: string;
    contact: string;
  };
  languageModal: {
    title: string;
    subtitle: string;
    continueLabel: string;
  };
  header: {
    cta: string;
  };
  hero: {
    eyebrow: string;
    headline: string;
    headlineHighlight: string;
    moto: string;
    subheadline: string;
    ctaPrimary: string;
    ctaSecondary: string;
    trustLine: string;
  };
  stats: StatItem[];
  appDemo: {
    eyebrow: string;
    title: string;
    subtitle: string;
    note: string;
    iframeTitle: string;
  };
  appFeatures: {
    eyebrow: string;
    title: string;
    subtitle: string;
    items: FeatureItem[];
    showcaseAlt: string;
  };
  about: {
    eyebrow: string;
    title: string;
    paragraphs: string[];
    calloutStat: string;
    calloutLabel: string;
  };
  phase1: {
    eyebrow: string;
    title: string;
    subtitle: string;
    description: string;
    villagesIntro: string;
    features: FeatureItem[];
  };
  phase2: {
    eyebrow: string;
    title: string;
    description: string;
    points: FeatureItem[];
  };
  phase3: {
    eyebrow: string;
    title: string;
    description: string;
    points: FeatureItem[];
  };
  howItWorks: {
    eyebrow: string;
    title: string;
    subtitle: string;
    steps: FeatureItem[];
  };
  villages: {
    eyebrow: string;
    title: string;
    subtitle: string;
    list: VillageItem[];
  };
  trust: {
    eyebrow: string;
    title: string;
    paragraphs: string[];
    points: FeatureItem[];
    foundersIntro: string;
    founders: FounderItem[];
  };
  sources: {
    title: string;
    intro: string;
    items: SourceItem[];
  };
  contact: {
    eyebrow: string;
    title: string;
    subtitle: string;
    whatsappLabel: string;
    phoneLabel: string;
    emailLabel: string;
    formNote: string;
  };
  footer: {
    tagline: string;
    quickLinksTitle: string;
    languagesTitle: string;
    contactTitle: string;
    rights: string;
  };
};

export type LanguageCode = 'en' | 'hi' | 'pa' | 'hry';

export const LANGUAGE_LABELS: Record<LanguageCode, string> = {
  en: 'English',
  hi: 'हिन्दी',
  pa: 'ਪੰਜਾਬੀ',
  hry: 'हरियाणवी',
};