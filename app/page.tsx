import { redirect } from 'next/navigation';

export default function Home() {
  // Serve the landing page from public/index.html
  redirect('/index.html');
}
