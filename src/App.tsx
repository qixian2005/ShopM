import { useMemo, useState } from "react";
import { ArrowRight, Search, ShoppingBag, Store, Menu, Star, Heart, SlidersHorizontal, MapPin, ShieldCheck, Sparkles } from "lucide-react";
import { products, shops } from "./data/demo";

const money = (value: number) => new Intl.NumberFormat("en-US").format(value) + " MMK";

export default function App() {
  const [query, setQuery] = useState("");
  const [category, setCategory] = useState("All");
  const [cartCount, setCartCount] = useState(0);
  const categories = ["All", "Home & Living", "Electronics", "Fashion"];
  const visible = useMemo(() => products.filter((p) =>
    (category === "All" || p.category === category) &&
    (p.name.toLowerCase().includes(query.toLowerCase()) || shops.find(s => s.id === p.shopId)?.name.toLowerCase().includes(query.toLowerCase()))
  ), [category, query]);

  return <div className="app-shell">
    <div className="announcement">A better way to shop independent <span>Discover something considered.</span></div>
    <header className="header">
      <a className="brand" href="#"><span className="brand-mark">S</span><span>shop<span className="brand-light">m</span></span></a>
      <nav><a className="active" href="#discover">Discover</a><a href="#shops">Shops</a><a href="#how">How it works</a></nav>
      <div className="header-actions"><button className="icon-button mobile-menu" aria-label="Menu"><Menu size={19}/></button><button className="icon-button" aria-label="Search"><Search size={19}/></button><button className="cart-button" aria-label="Shopping bag"><ShoppingBag size={18}/><span>Bag</span><b>{cartCount}</b></button><button className="sell-button" onClick={() => document.getElementById("seller")?.scrollIntoView({behavior:"smooth"})}>Start selling <ArrowRight size={15}/></button></div>
    </header>

    <main>
      <section className="hero" id="discover">
        <div className="hero-copy"><div className="eyebrow"><Sparkles size={14}/> THE MARKETPLACE, REIMAGINED</div><h1>Good things.<br/><em>Great shops.</em></h1><p>Meet the independent shops bringing thoughtful products and fresh ideas to your everyday.</p><div className="hero-ctas"><a className="primary-button" href="#products">Explore marketplace <ArrowRight size={17}/></a><a className="text-link" href="#shops">Meet the shops</a></div><div className="hero-proof"><div className="avatar-stack"><i>m</i><i>n</i><i>s</i></div><span><strong>Independent by nature.</strong><br/>Local shops, one destination.</span></div></div>
        <div className="hero-art"><div className="hero-image-main"><img src="https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=1100&q=90" alt="Warm, thoughtfully styled home interior"/></div><div className="floating-note"><span className="note-icon"><Store size={17}/></span><div><strong>Shop small, find more.</strong><small>Discover independent makers</small></div></div><div className="hero-stamp">CURATED<br/>WITH CARE <span>✳</span></div></div>
      </section>

      <section className="trust-strip"><div><ShieldCheck size={18}/><span>Seller-led storefronts</span></div><div><Store size={18}/><span>Independent businesses</span></div><div><ShoppingBag size={18}/><span>Direct shop checkout</span></div><div><Heart size={18}/><span>Made for discovery</span></div></section>

      <section className="section shops-section" id="shops"><div className="section-heading"><div><div className="eyebrow">A WORLD OF THEIR OWN</div><h2>Meet the <em>shops.</em></h2></div><a className="text-link" href="#products">Explore all shops <ArrowRight size={16}/></a></div><div className="shop-grid">{shops.map((shop, index) => <article className="shop-card" key={shop.id}><div className="shop-cover" style={{background:shop.accent}}><span className="shop-number">0{index+1}</span><span className="shop-monogram">{shop.initials}</span><span className="shop-category">{shop.category}</span></div><div className="shop-info"><div><h3>{shop.name}</h3><p>{shop.description}</p><small><MapPin size={12}/>{shop.location}</small></div><button className="round-arrow" aria-label={`Visit ${shop.name}`}><ArrowRight size={17}/></button></div></article>)}</div></section>

      <section className="section product-section" id="products"><div className="section-heading"><div><div className="eyebrow">THE GOOD FINDS</div><h2>Picked for <em>you.</em></h2></div><p className="section-subtitle">Distinctive finds from shops worth knowing.</p></div><div className="product-toolbar"><div className="category-tabs">{categories.map(c=><button key={c} className={category===c?"selected":""} onClick={()=>setCategory(c)}>{c}</button>)}</div><div className="sort-label"><SlidersHorizontal size={15}/> Curated selection</div></div><div className="product-grid">{visible.map(product=>{const shop=shops.find(s=>s.id===product.shopId)!;return <article className="product-card" key={product.id}><div className="product-image"><img src={product.image} alt={product.name}/>{product.badge&&<span className="product-badge">{product.badge}</span>}<button className="wishlist" aria-label="Add to wishlist"><Heart size={17}/></button><button className="quick-add" onClick={()=>setCartCount(n=>n+1)}>Add to bag <ArrowRight size={14}/></button></div><div className="product-meta"><span>{shop.name}</span><span><Star size={12} fill="currentColor"/> {product.rating} ({product.reviews})</span></div><h3>{product.name}</h3><div className="price-row"><strong>{money(product.price)}</strong>{product.oldPrice&&<del>{money(product.oldPrice)}</del>}</div></article>})}</div>{visible.length===0&&<div className="empty-state">No products found. Try another search or category.</div>}</section>

      <section className="seller-banner" id="seller"><div className="seller-mark"><Store size={25}/></div><div><div className="eyebrow">YOUR SHOP. YOUR STORY.</div><h2>Have something good<br/>to <em>share?</em></h2><p>Open your own shop, list your products and grow your business with ShopM.</p></div><a className="light-button" href="mailto:hello@shopm.example?subject=Open%20a%20ShopM%20store">Create your shop <ArrowRight size={17}/></a><div className="seller-decoration">S.</div></section>

      <section className="how-section" id="how"><div className="eyebrow">SIMPLE, BY DESIGN</div><h2>From their shop<br/>to <em>your door.</em></h2><div className="steps"><div><span>01</span><h3>Find your thing</h3><p>Explore independent shops and discover products you'll love.</p></div><div><span>02</span><h3>Pay the shop</h3><p>Place your order and pay the shop directly using its payment details.</p></div><div><span>03</span><h3>Delivered with care</h3><p>The seller confirms payment, prepares your order and ships it to you.</p></div></div></section>
    </main>
    <footer><a className="brand" href="#"><span className="brand-mark">S</span><span>shop<span className="brand-light">m</span></span></a><span>Independent shops. One thoughtful marketplace.</span><small>© 2026 ShopM</small></footer>
  </div>;
}
