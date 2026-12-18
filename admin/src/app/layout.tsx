import type { Metadata } from 'next';
import './globals.css';

export const metadata: Metadata = {
  title: 'Sacred Scroll Admin',
  description: 'Enterprise CMS & Editorial Dashboard for Sacred Scroll',
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body className="antialiased">{children}</body>
    </html>
  );
}
