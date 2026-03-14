#!/usr/bin/env python3
"""
JamesEdition Luxury Real Estate Scraper
Scrapes property listings from JamesEdition.com with fallback sample data generation.
"""

import argparse
import json
import os
import random
import re
import sys
import time
from pathlib import Path

try:
    import requests
    from bs4 import BeautifulSoup
except ImportError:
    print("Missing dependencies. Install with: pip install -r requirements.txt")
    sys.exit(1)

BASE_URL = "https://www.jamesedition.com"
SEARCH_URL = f"{BASE_URL}/real_estate/all"
DEFAULT_PARAMS = {"year_to": "2023", "order": "popular"}
DELAY = 1.5
HEADERS = {
    "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
    "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
    "Accept-Language": "en-US,en;q=0.9",
}

PROJECT_ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = PROJECT_ROOT / "data"
ASSETS_DIR = PROJECT_ROOT / "assets" / "images"


def slugify(text: str) -> str:
    text = text.lower().strip()
    text = re.sub(r"[^\w\s-]", "", text)
    text = re.sub(r"[\s_]+", "-", text)
    text = re.sub(r"-+", "-", text)
    return text[:80]


def extract_number(text: str) -> int:
    if not text:
        return 0
    nums = re.findall(r"[\d,]+", text.replace(",", ""))
    if nums:
        try:
            return int(nums[0].replace(",", ""))
        except ValueError:
            return 0
    return 0


def detect_property_type(title: str, description: str = "") -> str:
    combined = f"{title} {description}".lower()
    types = {
        "château": ["chateau", "château", "castle"],
        "Penthouse": ["penthouse"],
        "Estate": ["estate", "domain", "domaine"],
        "Palace": ["palace", "palazzo", "palais"],
        "Mansion": ["mansion", "manor"],
        "Townhouse": ["townhouse", "town house"],
        "Apartment": ["apartment", "flat", "condo"],
        "Villa": ["villa"],
    }
    for prop_type, keywords in types.items():
        if any(kw in combined for kw in keywords):
            return prop_type
    return "Villa"


def extract_tags(soup_detail, description: str = "") -> list:
    tags = []
    tag_keywords = {
        "sea view": ["sea view", "ocean view", "water view", "waterfront"],
        "pool": ["pool", "swimming"],
        "infinity pool": ["infinity pool"],
        "helipad": ["helipad", "helicopter"],
        "wine cellar": ["wine cellar", "wine room"],
        "home cinema": ["cinema", "theater", "theatre", "home theater"],
        "spa": ["spa", "sauna", "steam room", "hammam"],
        "gym": ["gym", "fitness"],
        "tennis court": ["tennis"],
        "private beach": ["private beach"],
        "panoramic view": ["panoramic", "360"],
        "smart home": ["smart home", "domotic", "automation"],
        "elevator": ["elevator", "lift"],
        "staff quarters": ["staff", "servant", "caretaker"],
        "golf course": ["golf"],
        "marina": ["marina", "dock", "berth"],
        "rooftop terrace": ["rooftop", "roof terrace"],
        "garden": ["garden", "landscap"],
        "vineyard": ["vineyard", "vine"],
        "ski-in/ski-out": ["ski-in", "ski out", "skiing"],
    }

    text = description.lower()
    if soup_detail:
        text += " " + soup_detail.get_text(" ", strip=True).lower()

    for tag, keywords in tag_keywords.items():
        if any(kw in text for kw in keywords):
            tags.append(tag)

    return tags[:6] if tags else ["luxury", "exclusive"]


def scrape_listing_page(session: requests.Session, url: str) -> list:
    """Scrape a single page of listings and return basic property data."""
    try:
        resp = session.get(url, headers=HEADERS, timeout=15)
        resp.raise_for_status()
    except requests.RequestException as e:
        print(f"  ⚠ Failed to fetch listing page: {e}")
        return []

    soup = BeautifulSoup(resp.text, "lxml")
    listings = []

    cards = soup.select("a.ListingCard, div.listing-card, article.property-card, a[href*='/real_estate/']")
    if not cards:
        cards = soup.find_all("a", href=re.compile(r"/real_estate/[^?]+"))

    seen_urls = set()
    for card in cards:
        href = card.get("href", "")
        if not href or "/real_estate/all" in href or href in seen_urls:
            continue
        if "/real_estate/" not in href:
            continue

        seen_urls.add(href)
        full_url = href if href.startswith("http") else BASE_URL + href

        slug = href.rstrip("/").split("/")[-1]
        if not slug or slug == "all":
            continue

        title_el = card.select_one("h3, h2, .title, .listing-title, .property-title")
        title = title_el.get_text(strip=True) if title_el else slug.replace("-", " ").title()

        price_el = card.select_one(".price, .listing-price, .property-price, span[class*='price']")
        price_text = price_el.get_text(strip=True) if price_el else ""

        location_el = card.select_one(".location, .listing-location, .property-location, span[class*='location']")
        location = location_el.get_text(strip=True) if location_el else ""

        img_el = card.select_one("img")
        img_url = ""
        if img_el:
            img_url = img_el.get("src", "") or img_el.get("data-src", "") or img_el.get("data-lazy-src", "")

        listings.append({
            "url": full_url,
            "slug": slug,
            "title": title,
            "price_text": price_text,
            "location": location,
            "thumbnail": img_url,
        })

    return listings


def scrape_detail_page(session: requests.Session, url: str) -> dict:
    """Scrape a single property detail page."""
    try:
        resp = session.get(url, headers=HEADERS, timeout=15)
        resp.raise_for_status()
    except requests.RequestException as e:
        print(f"  ⚠ Failed to fetch detail page: {e}")
        return {}

    soup = BeautifulSoup(resp.text, "lxml")
    data = {}

    # Description
    desc_el = soup.select_one(".description, .listing-description, .property-description, [class*='description']")
    if desc_el:
        data["description"] = desc_el.get_text(" ", strip=True)[:300]

    # Images
    images = []
    img_els = soup.select("img[src*='jamesedition'], img[data-src*='jamesedition'], img.gallery-image, .carousel img, .slider img")
    if not img_els:
        img_els = soup.select("img[src*='http']")
    for img in img_els[:5]:
        src = img.get("src", "") or img.get("data-src", "")
        if src and "logo" not in src.lower() and "icon" not in src.lower():
            images.append(src)
    data["images"] = images[:5]

    # Specs
    spec_els = soup.select(".spec, .detail, .feature, [class*='spec'], [class*='detail'] li")
    spec_text = " ".join(el.get_text(" ", strip=True) for el in spec_els)

    bed_match = re.search(r"(\d+)\s*(?:bed|chambre|camera)", spec_text, re.I)
    data["bedrooms"] = int(bed_match.group(1)) if bed_match else 0

    bath_match = re.search(r"(\d+)\s*(?:bath|salle de bain|bagn)", spec_text, re.I)
    data["bathrooms"] = int(bath_match.group(1)) if bath_match else 0

    area_match = re.search(r"([\d,]+)\s*(?:m²|sqm|sq\.?\s*m)", spec_text, re.I)
    data["surface_m2"] = extract_number(area_match.group(1)) if area_match else 0

    data["tags"] = extract_tags(soup, data.get("description", ""))

    return data


def download_images(images: list, property_id: str, skip: bool = False) -> list:
    """Download images to assets/images/{id}/ directory."""
    if skip or not images:
        return images

    img_dir = ASSETS_DIR / property_id
    img_dir.mkdir(parents=True, exist_ok=True)
    local_paths = []

    for i, url in enumerate(images):
        filename = f"img_{i}.jpg"
        filepath = img_dir / filename
        try:
            resp = requests.get(url, headers=HEADERS, timeout=10, stream=True)
            resp.raise_for_status()
            with open(filepath, "wb") as f:
                for chunk in resp.iter_content(8192):
                    f.write(chunk)
            local_paths.append(str(filepath.relative_to(PROJECT_ROOT)))
        except Exception:
            local_paths.append(url)

    return local_paths


def scrape_properties(limit: int = 50, skip_images: bool = False) -> list:
    """Main scraping function."""
    session = requests.Session()
    all_listings = []
    page = 1

    print(f"🔍 Scraping JamesEdition listings (target: {limit})...")

    while len(all_listings) < limit:
        params = {**DEFAULT_PARAMS, "page": str(page)}
        url = f"{SEARCH_URL}?" + "&".join(f"{k}={v}" for k, v in params.items())

        print(f"  📄 Fetching page {page}...")
        listings = scrape_listing_page(session, url)

        if not listings:
            print(f"  ⚠ No listings found on page {page}, stopping.")
            break

        all_listings.extend(listings)
        page += 1
        time.sleep(DELAY)

    all_listings = all_listings[:limit]
    properties = []

    for i, listing in enumerate(all_listings):
        print(f"  [{i+1}/{len(all_listings)}] Scraping: {listing['title'][:50]}...")

        time.sleep(DELAY)
        detail = scrape_detail_page(session, listing["url"])

        price_raw = extract_number(listing["price_text"])
        currency = "EUR"
        if "$" in listing["price_text"]:
            currency = "USD"
        elif "£" in listing["price_text"]:
            currency = "GBP"

        images = detail.get("images", [])
        if listing["thumbnail"] and listing["thumbnail"] not in images:
            images.insert(0, listing["thumbnail"])
        images = images[:5]

        if not skip_images:
            images = download_images(images, listing["slug"], skip_images)

        prop = {
            "id": listing["slug"],
            "title": listing["title"],
            "location": listing["location"] or "Unknown",
            "price": listing["price_text"] or f"€{price_raw:,}",
            "price_raw": price_raw,
            "currency": currency,
            "bedrooms": detail.get("bedrooms", 0),
            "bathrooms": detail.get("bathrooms", 0),
            "surface_m2": detail.get("surface_m2", 0),
            "property_type": detect_property_type(listing["title"], detail.get("description", "")),
            "description": detail.get("description", "A stunning luxury property in a prime location.")[:300],
            "images": images,
            "url": listing["url"],
            "tags": detail.get("tags", ["luxury", "exclusive"]),
        }
        properties.append(prop)

    return properties


def generate_sample_data(limit: int = 50) -> list:
    """Generate realistic sample luxury property data."""
    print(f"🎲 Generating {limit} sample luxury properties...")

    names = [
        ("Villa Aurora", "Cannes, France"),
        ("Palazzo del Mare", "Amalfi Coast, Italy"),
        ("Château de la Roche", "Loire Valley, France"),
        ("The Pinnacle", "Dubai, UAE"),
        ("Villa Serenity", "Mykonos, Greece"),
        ("Casa del Sol", "Marbella, Spain"),
        ("Alpine Lodge", "Gstaad, Switzerland"),
        ("The Belvedere", "Lake Como, Italy"),
        ("Villa Océane", "Saint-Tropez, France"),
        ("Maison Royale", "Monaco"),
        ("The Hamptons Estate", "New York, USA"),
        ("Villa Paradiso", "Sardinia, Italy"),
        ("Château Mont-Blanc", "Megève, France"),
        ("The Crest", "Beverly Hills, USA"),
        ("Penthouse Azure", "London, UK"),
        ("Villa Thalassa", "Santorini, Greece"),
        ("Estate Primavera", "Tuscany, Italy"),
        ("The Oasis", "Palm Jumeirah, Dubai"),
        ("Villa Jade", "Bali, Indonesia"),
        ("Maison de la Plage", "Ibiza, Spain"),
        ("The Summit", "Aspen, USA"),
        ("Palazzo Reale", "Venice, Italy"),
        ("Villa Magnolia", "Cap Ferrat, France"),
        ("The Residence", "Knightsbridge, London"),
        ("Casa Bianca", "Costa Smeralda, Italy"),
        ("Château des Vignes", "Bordeaux, France"),
        ("Villa Coral", "Turks and Caicos"),
        ("The Penthouse Collection", "Manhattan, New York"),
        ("Estate Montagne", "Verbier, Switzerland"),
        ("Villa Émeraude", "Provence, France"),
        ("Palazzo Adriatico", "Dubrovnik, Croatia"),
        ("The Cliff House", "Big Sur, USA"),
        ("Villa Diamant", "Côte d'Azur, France"),
        ("Casa Tropical", "Tulum, Mexico"),
        ("The Grand Estate", "Cotswolds, UK"),
        ("Villa Sunset", "Positano, Italy"),
        ("Maison Étoile", "Paris, France"),
        ("The Waterfront", "Sydney, Australia"),
        ("Villa Soleil", "Nice, France"),
        ("Palazzo Versace", "Gold Coast, Australia"),
        ("Estate Royal", "Geneva, Switzerland"),
        ("Villa Luna", "Capri, Italy"),
        ("The Manor", "Hampstead, London"),
        ("Casa Panorama", "Mallorca, Spain"),
        ("Château Lumière", "Cannes, France"),
        ("Villa Aqua", "Phuket, Thailand"),
        ("The Beacon", "Miami Beach, USA"),
        ("Domaine des Oliviers", "Grasse, France"),
        ("Villa Celeste", "Porto Cervo, Italy"),
        ("The Heritage", "Edinburgh, UK"),
        ("Estate Elysée", "Cap d'Antibes, France"),
        ("Villa Riviera", "Monte Carlo, Monaco"),
        ("The Lookout", "Queenstown, New Zealand"),
        ("Palazzo Medici", "Florence, Italy"),
        ("Villa Blanche", "Ramatuelle, France"),
    ]

    property_types = ["Villa", "Penthouse", "Château", "Estate", "Mansion", "Palace", "Townhouse"]
    currencies_by_location = {
        "France": ("EUR", "€"), "Italy": ("EUR", "€"), "Spain": ("EUR", "€"),
        "Greece": ("EUR", "€"), "Monaco": ("EUR", "€"), "Croatia": ("EUR", "€"),
        "Switzerland": ("CHF", "CHF"), "UK": ("GBP", "£"), "London": ("GBP", "£"),
        "USA": ("USD", "$"), "New York": ("USD", "$"), "Dubai": ("USD", "$"),
        "UAE": ("USD", "$"), "Australia": ("AUD", "A$"), "Indonesia": ("USD", "$"),
        "Thailand": ("USD", "$"), "Mexico": ("USD", "$"), "New Zealand": ("NZD", "NZ$"),
    }

    all_tags = [
        "sea view", "pool", "infinity pool", "helipad", "wine cellar",
        "home cinema", "spa", "gym", "tennis court", "private beach",
        "panoramic view", "smart home", "elevator", "staff quarters",
        "golf course", "marina", "rooftop terrace", "garden", "vineyard",
        "ski-in/ski-out",
    ]

    descriptions = [
        "An extraordinary residence offering unparalleled luxury and breathtaking views. This masterfully designed property features the finest materials and craftsmanship throughout, creating an atmosphere of refined elegance.",
        "Nestled in one of the world's most prestigious locations, this exceptional property combines timeless architecture with modern amenities. Every detail has been carefully curated to provide the ultimate living experience.",
        "A rare gem in a coveted location, this stunning property boasts magnificent interiors, expansive outdoor spaces, and world-class amenities. The perfect retreat for the most discerning buyer.",
        "This architectural masterpiece sits on a prime plot with sweeping views. Featuring state-of-the-art technology, premium finishes, and generous living spaces designed for both entertainment and privacy.",
        "An iconic residence that redefines luxury living. From the grand entrance to the meticulously landscaped gardens, every element reflects sophistication and attention to detail at the highest level.",
        "Spectacular property offering a rare combination of privacy, luxury, and location. The interiors showcase exquisite design with hand-selected materials from around the world.",
        "A trophy property in an unrivaled setting. This magnificent residence offers resort-style amenities, stunning architecture, and seamless indoor-outdoor living at its finest.",
        "Prestigious estate featuring elegant proportions, premium finishes, and breathtaking surroundings. A true sanctuary that offers the pinnacle of refined living.",
    ]

    properties = []
    used_indices = set()

    for i in range(min(limit, len(names))):
        idx = i
        used_indices.add(idx)
        name, location = names[idx]
        slug = slugify(name)

        # Determine currency
        currency_code, currency_symbol = "EUR", "€"
        for loc_key, (code, symbol) in currencies_by_location.items():
            if loc_key.lower() in location.lower():
                currency_code, currency_symbol = code, symbol
                break

        price_raw = random.choice([
            2500000, 3200000, 4500000, 5800000, 6900000, 7500000,
            8900000, 9500000, 12500000, 15000000, 18500000, 22000000,
            28000000, 35000000, 42000000, 55000000, 68000000, 85000000,
            95000000, 120000000, 150000000,
        ])

        price_formatted = f"{currency_symbol}{price_raw:,}"
        bedrooms = random.randint(4, 15)
        bathrooms = random.randint(3, min(bedrooms + 2, 12))
        surface = random.randint(300, 5000)
        prop_type = random.choice(property_types)

        if "château" in name.lower() or "chateau" in name.lower():
            prop_type = "Château"
        elif "penthouse" in name.lower():
            prop_type = "Penthouse"
        elif "estate" in name.lower() or "domaine" in name.lower():
            prop_type = "Estate"
        elif "palazzo" in name.lower():
            prop_type = "Palace"
        elif "manor" in name.lower() or "maison" in name.lower():
            prop_type = "Mansion"

        num_images = random.randint(3, 5)
        images = [
            f"https://picsum.photos/seed/{slug}-{j}/800/600"
            for j in range(num_images)
        ]

        num_tags = random.randint(3, 6)
        tags = random.sample(all_tags, num_tags)

        desc = random.choice(descriptions)[:300]

        prop = {
            "id": slug,
            "title": name,
            "location": location,
            "price": price_formatted,
            "price_raw": price_raw,
            "currency": currency_code,
            "bedrooms": bedrooms,
            "bathrooms": bathrooms,
            "surface_m2": surface,
            "property_type": prop_type,
            "description": desc,
            "images": images,
            "url": f"https://www.jamesedition.com/real_estate/{slug}",
            "tags": tags,
        }
        properties.append(prop)

        print(f"  [{i+1}/{limit}] Generated: {name} in {location}")

    return properties


def save_properties(properties: list) -> str:
    """Save properties to data/properties.json."""
    DATA_DIR.mkdir(parents=True, exist_ok=True)
    output_path = DATA_DIR / "properties.json"

    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(properties, f, indent=2, ensure_ascii=False)

    return str(output_path)


def main():
    parser = argparse.ArgumentParser(description="Scrape luxury properties from JamesEdition.com")
    parser.add_argument("--limit", type=int, default=50, help="Number of properties to scrape (default: 50)")
    parser.add_argument("--skip-images", action="store_true", help="Skip downloading images")
    parser.add_argument("--sample", action="store_true", help="Generate sample data instead of scraping")
    args = parser.parse_args()

    if args.sample:
        properties = generate_sample_data(args.limit)
    else:
        properties = scrape_properties(args.limit, args.skip_images)
        if not properties:
            print("\n⚠ Scraping returned no results. Falling back to sample data...")
            properties = generate_sample_data(args.limit)

    output_path = save_properties(properties)
    print(f"\n✅ Done! {len(properties)} properties saved to {output_path}")


if __name__ == "__main__":
    main()
