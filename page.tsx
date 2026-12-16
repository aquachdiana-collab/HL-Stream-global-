import Link from "next/link";
import { Radio, Search, Video, Users, MessageCircle, Sparkles } from "lucide-react";

const features = [
  { icon: Video, title: "Video feed", detail: "Discover creators and watch videos in one scrollable feed." },
  { icon: Radio, title: "Go live", detail: "A home for live broadcasts and real-time audience interaction." },
  { icon: Users, title: "Find your people", detail: "Build a community with friends, followers and channels." },
  { icon: MessageCircle, title: "Stay connected", detail: "Private conversations and calls are part of the roadmap." }
];

export default function HomePage() {
  return (
    <main className="shell">
      <nav className="topbar">
        <Link href="/" className="brand"><span className="brand-mark">HL</span><span>HL <b>STREAM</b></span></Link>
        <div className="nav-actions">
          <Link href="/discover" className="nav-link"><Search size={17}/> Discover</Link>
          <Link href="/login" className="button button-ghost">Log in</Link>
          <Link href="/signup" className="button button-primary">Create account</Link>
        </div>
      </nav>

      <section className="hero">
        <div className="eyebrow"><Sparkles size={15}/> YOUR WORLD. YOUR STREAM.</div>
        <h1>Connect. Create.<br/><span>Stream. Share.</span></h1>
        <p className="hero-copy">Meet your community, share your creativity and discover what the world is watching — all in one place.</p>
        <div className="hero-actions">
          <Link href="/signup" className="button button-primary button-large">Get started <span>→</span></Link>
          <Link href="/discover" className="button button-ghost button-large">Explore HL STREAM</Link>
        </div>
        <div className="hero-note"><span className="pulse"/> A new space for creators and communities</div>
        <div className="orb orb-one"/><div className="orb orb-two"/>
      </section>

      <section className="features">
        <div className="section-heading"><span>BUILT TO BRING PEOPLE TOGETHER</span><h2>More than a video feed.</h2></div>
        <div className="feature-grid">
          {features.map(({icon: Icon, title, detail}) => (
            <article className="feature-card" key={title}>
              <div className="feature-icon"><Icon size={21}/></div>
              <h3>{title}</h3><p>{detail}</p>
            </article>
          ))}
        </div>
      </section>
      <footer><span className="brand small"><span className="brand-mark">HL</span> HL STREAM</span><span>Connect. Create. Stream. Share.</span></footer>
    </main>
  );
}
