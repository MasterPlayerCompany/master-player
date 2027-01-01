const featured = [
  { title: "Universos por descubrir", type: "PELÍCULA DESTACADA", description: "Encuentra tu próxima historia favorita y disfruta cada momento.", tone: "violet", year: "2026" },
  { title: "Historias que conectan", type: "SERIES", description: "Nuevos mundos, personajes inolvidables y episodios para maratonear.", tone: "blue", year: "NUEVOS EPISODIOS" },
  { title: "Siempre en vivo", type: "TELEVISIÓN EN VIVO", description: "Accede a tus canales favoritos desde un solo lugar.", tone: "orange", year: "EN DIRECTO" },
];

const categories = ["Acción", "Drama", "Comedia", "Documentales", "Ciencia ficción", "Familia"];

export default function Home() {
  return (
    <main className="site-shell">
      <header className="topbar">
        <a className="brand" href="#" aria-label="Master Player inicio">
          <span className="brand-mark">M</span>
          <span>MASTER<span className="brand-light">PLAYER</span></span>
        </a>
        <nav className="main-nav" aria-label="Navegación principal">
          <a className="active" href="#inicio">Inicio</a>
          <a href="#peliculas">Películas</a>
          <a href="#series">Series</a>
          <a href="#tv">TV en vivo</a>
        </nav>
        <div className="top-actions">
          <button className="icon-button" aria-label="Buscar">⌕</button>
          <button className="profile-button"><span className="profile-dot">M</span><span>Mi cuenta</span></button>
        </div>
      </header>

      <section className="hero" id="inicio">
        <div className="hero-copy">
          <span className="eyebrow"><span className="live-dot" /> TU ENTRETENIMIENTO COMIENZA AQUÍ</span>
          <h1>Todo lo que<br />te gusta, <span>en un solo lugar.</span></h1>
          <p>Películas, series y televisión en vivo. Descubre, explora y disfruta tu contenido favorito con Master Player.</p>
          <div className="hero-actions">
            <a className="primary-button" href="#explorar">Explorar contenido <span>→</span></a>
            <a className="secondary-button" href="#tv">Ver TV en vivo <span>↗</span></a>
          </div>
          <div className="hero-note"><span className="note-icon">✦</span> Una experiencia diseñada para disfrutar.</div>
        </div>
        <div className="hero-art" aria-label="Ilustración abstracta de entretenimiento">
          <div className="art-orbit orbit-one" />
          <div className="art-orbit orbit-two" />
          <div className="art-glow" />
          <div className="play-card"><span className="play-symbol">▶</span></div>
          <div className="floating-tag tag-top">MASTER <b>ORIGINALS</b></div>
          <div className="floating-tag tag-bottom"><span className="live-dot" /> EXPERIENCIA PREMIUM</div>
          <div className="art-caption">TU PRÓXIMA HISTORIA<br /><strong>EMPIEZA AQUÍ.</strong></div>
        </div>
        <div className="hero-index"><span>01</span><i /> 03</div>
      </section>

      <section className="content-section" id="explorar">
        <div className="section-heading">
          <div><span className="section-kicker">DESCUBRE ALGO NUEVO</span><h2>Explora Master Player</h2></div>
          <a href="#categorias" className="text-link">Ver categorías <span>→</span></a>
        </div>
        <div className="feature-grid">
          {featured.map((item) => (
            <article className={`feature-card ${item.tone}`} key={item.title}>
              <div className="feature-art"><span className="feature-orb" /><span className="feature-number">{item.year}</span><span className="feature-play">▶</span></div>
              <div className="feature-info"><span>{item.type}</span><h3>{item.title}</h3><p>{item.description}</p></div>
            </article>
          ))}
        </div>
      </section>

      <section className="category-section" id="categorias">
        <div className="section-heading"><div><span className="section-kicker">A TU MANERA</span><h2>¿Qué quieres ver hoy?</h2></div></div>
        <div className="category-list">{categories.map((category, index) => <a href="#explorar" key={category}><span>0{index + 1}</span>{category}<b>↗</b></a>)}</div>
      </section>

      <footer><a className="brand footer-brand" href="#inicio"><span className="brand-mark">M</span><span>MASTER<span className="brand-light">PLAYER</span></span></a><span>© 2026 Master Player. Todos los derechos reservados.</span><span>ENTRETENIMIENTO SIN LÍMITES.</span></footer>
    </main>
  );
}
