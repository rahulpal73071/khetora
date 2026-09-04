import type { Metadata, Viewport } from 'next';
import { Mukta, Mukta_Mahee, Baloo_2, Baloo_Paaji_2 } from 'next/font/google';
import './globals.css';
import { LanguageProvider } from '@/context/LanguageContext';

// Body text: Mukta / Mukta Mahee - a multi-script family purpose-built for
// Indian languages (Devanagari + Gurmukhi + Latin), chosen for legibility.
const mukta = Mukta({
  variable: '--font-mukta',
  subsets: ['latin', 'devanagari'],
  weight: ['400', '500', '600', '700', '800'],
  display: 'swap',
});

const muktaMahee = Mukta_Mahee({
  variable: '--font-mukta-mahee',
  subsets: ['latin', 'gurmukhi'],
  weight: ['400', '500', '600', '700', '800'],
  display: 'swap',
});

// Display text: Baloo 2 / Baloo Paaji 2 - the same superfamily's rounded,
// warm, high-personality display siblings. Used sparingly, only for
// headlines, so the character shows without hurting readability.
const baloo2 = Baloo_2({
  variable: '--font-baloo2',
  subsets: ['latin', 'devanagari'],
  weight: ['500', '600', '700', '800'],
  display: 'swap',
});

const balooPaaji2 = Baloo_Paaji_2({
  variable: '--font-baloo-paaji2',
  subsets: ['latin', 'gurmukhi'],
  weight: ['500', '600', '700', '800'],
  display: 'swap',
});

export const metadata: Metadata = {
  title: 'Khetora — Built With Haryana\u2019s Farmers, Not Just For Them',
  description:
    'Khetora is a self-funded, farmer-first platform for Haryana, built on a completed survey of farmers across Bhiwani, Hisar, Rohtak and Charkhi Dadri districts.',
  icons: {
    icon: '/images/logo/khetora_logo.png',
    shortcut: '/images/logo/khetora_logo.png',
    apple: '/images/logo/khetora_logo.png',
  },
};

export const viewport: Viewport = {
  width: 'device-width',
  initialScale: 1,
  themeColor: '#1F4D36',
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html
      lang="en"
      className={`${mukta.variable} ${muktaMahee.variable} ${baloo2.variable} ${balooPaaji2.variable}`}
    >
      <body className="antialiased bg-bg text-ink">
        <LanguageProvider>{children}</LanguageProvider>
      </body>
    </html>
  );
}
