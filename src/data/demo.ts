import type { Product, Shop } from "../types";

export const shops: Shop[] = [
  { id: "s1", name: "Mori Living", slug: "mori-living", description: "Thoughtful objects for calmer everyday living.", category: "Home & Living", location: "Yangon", rating: 4.9, initials: "ML", accent: "#d9e8df" },
  { id: "s2", name: "Northstar Goods", slug: "northstar-goods", description: "Everyday carry, tech and useful essentials.", category: "Electronics", location: "Mandalay", rating: 4.8, initials: "NG", accent: "#dce5f7" },
  { id: "s3", name: "Sunday Studio", slug: "sunday-studio", description: "Small-batch style made for daily moments.", category: "Fashion", location: "Naypyidaw", rating: 4.9, initials: "SS", accent: "#f2dfd8" },
];

export const products: Product[] = [
  { id: "p1", shopId: "s1", name: "Ceramic Table Lamp", category: "Home & Living", price: 68500, oldPrice: 79000, rating: 4.9, reviews: 128, image: "https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=900&q=85", badge: "BESTSELLER" },
  { id: "p2", shopId: "s2", name: "Studio Wireless Headphones", category: "Electronics", price: 129000, rating: 4.8, reviews: 86, image: "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=900&q=85", badge: "POPULAR" },
  { id: "p3", shopId: "s3", name: "Everyday Canvas Tote", category: "Fashion", price: 28500, rating: 4.9, reviews: 204, image: "https://images.unsplash.com/photo-1590874103328-eac38a683ce7?auto=format&fit=crop&w=900&q=85" },
  { id: "p4", shopId: "s1", name: "Minimalist Stoneware Set", category: "Home & Living", price: 46000, rating: 4.7, reviews: 59, image: "https://images.unsplash.com/photo-1490312278390-ab64016e0aa9?auto=format&fit=crop&w=900&q=85" },
];
