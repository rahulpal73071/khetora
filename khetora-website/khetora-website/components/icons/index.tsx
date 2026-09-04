import { SVGProps } from 'react';

type IconProps = SVGProps<SVGSVGElement>;

const base = {
  viewBox: '0 0 40 40',
  fill: 'none',
  stroke: 'currentColor',
  strokeWidth: 1.75,
  strokeLinecap: 'round' as const,
  strokeLinejoin: 'round' as const,
};

export function WheatIcon(props: IconProps) {
  return (
    <svg {...base} {...props}>
      <path d="M20 34V10" />
      <path d="M20 12c-3-1-4-4-3-7 3 1 4 4 3 7Z" />
      <path d="M20 12c3-1 4-4 3-7-3 1-4 4-3 7Z" />
      <path d="M20 18c-3-1-4-4-3-7 3 1 4 4 3 7Z" />
      <path d="M20 18c3-1 4-4 3-7-3 1-4 4-3 7Z" />
      <path d="M20 24c-3-1-4-4-3-7 3 1 4 4 3 7Z" />
      <path d="M20 24c3-1 4-4 3-7-3 1-4 4-3 7Z" />
      <path d="M15 34h10" />
    </svg>
  );
}

export function HandshakeIcon(props: IconProps) {
  return (
    <svg {...base} {...props}>
      <path d="M4 20l7-6 5 4 3-3 4 4" />
      <path d="M11 14l7 7-3 3a2.1 2.1 0 0 1-3-3" />
      <path d="M18 18l3 3-2.5 2.5a2 2 0 0 1-3-3" />
      <path d="M23 15l6 6-2 2" />
      <path d="M27 21l-2 2" />
      <path d="M4 20l3 3" />
    </svg>
  );
}

export function ChatIcon(props: IconProps) {
  return (
    <svg {...base} {...props}>
      <path d="M6 10h22a3 3 0 0 1 3 3v10a3 3 0 0 1-3 3H16l-7 6v-6H6a3 3 0 0 1-3-3V13a3 3 0 0 1 3-3Z" />
      <path d="M11 17h14" />
      <path d="M11 21h9" />
    </svg>
  );
}

export function CloudSunIcon(props: IconProps) {
  return (
    <svg {...base} {...props}>
      <circle cx="13" cy="12" r="4" />
      <path d="M13 4v2M13 18v2M5 12H7M19 12h2M7.5 6.5l1.4 1.4M18.5 6.5l-1.4 1.4" />
      <path d="M11 24a5 5 0 0 1 9.6-2 4.5 4.5 0 0 1 1.4 8.7H12a4 4 0 0 1-1-7.9Z" />
    </svg>
  );
}

export function TractorIcon(props: IconProps) {
  return (
    <svg {...base} {...props}>
      <circle cx="12" cy="29" r="5" />
      <circle cx="30" cy="26" r="3.2" />
      <path d="M12 24V13h8l6 7h4a2 2 0 0 1 2 2v4h-3" />
      <path d="M20 13V9h5" />
      <path d="M16.8 26h9.9" />
      <path d="M9 13h3" />
    </svg>
  );
}

export function RupeeIcon(props: IconProps) {
  return (
    <svg {...base} {...props}>
      <path d="M12 9h16" />
      <path d="M12 15h16" />
      <path d="M12 9c8 0 9 12 0 12" />
      <path d="M12 21l10 10" />
    </svg>
  );
}

export function MapPinIcon(props: IconProps) {
  return (
    <svg {...base} {...props}>
      <path d="M20 35s11-11.5 11-19.5S27.7 4 20 4 9 8 9 15.5 20 35 20 35Z" />
      <circle cx="20" cy="15.5" r="4" />
    </svg>
  );
}

export function WhatsAppIcon(props: IconProps) {
  return (
    <svg {...base} {...props}>
      <path d="M8 32l2.2-6.4A13 13 0 1 1 15.8 30L8 32Z" />
      <path d="M14 15.5c0-1 1-2.5 2-2.2 1 .3 1.6 2.4 2 3.2.3.6-.2 1.2-.7 1.7-.6.6-.9.9-.5 1.7.7 1.5 2.6 3.3 4.1 4 .8.4 1.1.1 1.7-.5.5-.5 1.1-1 1.7-.7.8.4 2.9 1 3.2 2 .3 1-1.2 2-2.2 2-2 0-5-1.1-7.5-3.6S14 17.5 14 15.5Z" />
    </svg>
  );
}

export function PhoneIcon(props: IconProps) {
  return (
    <svg {...base} {...props}>
      <path d="M9 7h6l2 6-3.5 2.5a16 16 0 0 0 7 7L23 19l6 2v6a3 3 0 0 1-3.2 3C15 29.4 10.6 25 8 15.2A3 3 0 0 1 9 7Z" />
    </svg>
  );
}

export function MailIcon(props: IconProps) {
  return (
    <svg {...base} {...props}>
      <rect x="5" y="9" width="30" height="22" rx="3" />
      <path d="M6 11l14 11 14-11" />
    </svg>
  );
}

export function ShieldIcon(props: IconProps) {
  return (
    <svg {...base} {...props}>
      <path d="M20 4l13 5v9c0 9-5.6 14.7-13 18C12.6 32.7 7 27 7 18V9l13-5Z" />
      <path d="M14.5 19.5l3.5 3.5 7.5-8" />
    </svg>
  );
}

export function TruckIcon(props: IconProps) {
  return (
    <svg {...base} {...props}>
      <rect x="4" y="13" width="17" height="13" rx="1.5" />
      <path d="M21 17h6l5 4.5V26h-11" />
      <circle cx="11" cy="29" r="3" />
      <circle cx="27" cy="29" r="3" />
    </svg>
  );
}

export function SproutIcon(props: IconProps) {
  return (
    <svg {...base} {...props}>
      <path d="M20 35V20" />
      <path d="M20 20c-6 0-10-4-10-10 6 0 10 4 10 10Z" />
      <path d="M20 15c4-1 7-5 6-11-5 1-8 5-6 11Z" />
      <path d="M14 35h12" />
    </svg>
  );
}

export function UsersIcon(props: IconProps) {
  return (
    <svg {...base} {...props}>
      <circle cx="14" cy="13" r="5" />
      <path d="M4 32c0-6.6 4.5-10 10-10s10 3.4 10 10" />
      <circle cx="28" cy="15" r="4" />
      <path d="M24 22.5c4.3.3 7.7 3.5 8 9.5" />
    </svg>
  );
}

export function CoinsStackIcon(props: IconProps) {
  return (
    <svg {...base} {...props}>
      <ellipse cx="20" cy="10" rx="10" ry="4" />
      <path d="M10 10v7c0 2.2 4.5 4 10 4s10-1.8 10-4v-7" />
      <path d="M10 17v7c0 2.2 4.5 4 10 4s10-1.8 10-4v-7" />
      <path d="M10 24v6c0 2.2 4.5 4 10 4s10-1.8 10-4v-6" />
    </svg>
  );
}

export function SchemeIcon(props: IconProps) {
  return (
    <svg {...base} {...props}>
      <rect x="8" y="4" width="24" height="32" rx="3" />
      <path d="M14 13h12M14 19h12M14 25h7" />
      <circle cx="27" cy="27" r="6" />
      <path d="M24.5 27l1.8 1.8L29.5 25" />
    </svg>
  );
}

export function RoutePathIcon(props: IconProps) {
  return (
    <svg {...base} {...props}>
      <path d="M6 30c6-10 8-14 14-14s8 4 14 14" className="trail-dash" />
      <circle cx="6" cy="30" r="2" />
      <circle cx="20" cy="16" r="2" />
      <circle cx="34" cy="30" r="2" />
    </svg>
  );
}