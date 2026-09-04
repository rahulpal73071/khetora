'use client';

import { useLanguage, fontClassFor } from '@/context/LanguageContext';
import { LoadingSplash } from '@/components/LoadingSplash';
import { LanguageModal } from '@/components/LanguageModal';
import { Header } from '@/components/Header';
import { Hero } from '@/components/Hero';
import { AppDemoSection } from '@/components/AppDemoSection';
import { StatsBar } from '@/components/StatsBar';
import { AboutSection } from '@/components/AboutSection';
import { AppFeaturesSection } from '@/components/AppFeaturesSection';
import { Phase1Section } from '@/components/Phase1Section';
import { Phase2Section } from '@/components/Phase2Section';
import { Phase3Section } from '@/components/Phase3Section';
import { HowItWorks } from '@/components/HowItWorks';
import { VillagesSection } from '@/components/VillagesSection';
import { TrustSection } from '@/components/TrustSection';
import { SourcesSection } from '@/components/SourcesSection';
import { ContactSection } from '@/components/ContactSection';
import { Footer } from '@/components/Footer';

export default function Home() {
  const { language } = useLanguage();

  return (
    <div className={fontClassFor(language)}>
      <LoadingSplash />
      <LanguageModal />
      <Header />
      <main>
        <Hero />
        <AppDemoSection />
        <StatsBar />
        <AppFeaturesSection />
        <AboutSection />
        <Phase1Section />
        <Phase2Section />
        <Phase3Section />
        <HowItWorks />
        <VillagesSection />
        <TrustSection />
        <SourcesSection />
        <ContactSection />
      </main>
      <Footer />
    </div>
  );
}