CREATE TABLE IF NOT EXISTS public.product1 (
    id BIGINT PRIMARY KEY,
    title TEXT NOT NULL,
    price NUMERIC(12, 2),
    description TEXT,
    category TEXT,
    image TEXT,
    rating_rate NUMERIC(3, 1),
    rating_count INTEGER
);