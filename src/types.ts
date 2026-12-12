export type Shop = {
  id: string;
  name: string;
  slug: string;
  description: string;
  category: string;
  location: string;
  rating: number;
  initials: string;
  accent: string;
};

export type Product = {
  id: string;
  shopId: string;
  name: string;
  category: string;
  price: number;
  oldPrice?: number;
  rating: number;
  reviews: number;
  image: string;
  badge?: string;
};
