import type { Metadata } from 'next';
import './globals.css';

export const metadata: Metadata = {
  title: 'VoltRoute — Smart EV Trip Planner',
  description: 'Plan smarter EV journeys with accurate cost, battery, and charging intelligence across India.',
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className="light">
      <body className="font-body">{children}</body>
    </html>
  );
}
