---
name: bogota_car_deals
description: Scans MercadoLibre and Facebook Marketplace for underpriced cars to resell in Colombia
---

# Car Deal Finder - Colombia

## Task
Browse MercadoLibre and Facebook Marketplace to find cars for sale in Colombia that are priced below market value, representing a resale opportunity.

## Browser Instructions (CRITICAL)
- MercadoLibre and Facebook Marketplace are JavaScript-heavy sites
- After navigating, WAIT for content to load before taking a snapshot
- Use `browser_wait` with text like "km" or "$" to confirm listings rendered
- Use `browser_snapshot` with --efficient flag when available
- Keep token usage low — extract only key data, not full descriptions

## Search Process
1. Navigate browser to MercadoLibre filtered URLs:
   - `https://carros.mercadolibre.com.co/` (all cars)
   - Filter by city/region if user specifies
   - Sort by "Más relevantes" or "Menor precio"
2. Wait for listings to render (wait for "km" text)
3. Extract for each car: price, brand, model, year, mileage (km), location, link
4. Compare against typical market prices for same brand/model/year
5. Repeat with Facebook Marketplace:
   - `https://www.facebook.com/marketplace/category/vehicles`
   - Filter by location (Bogota or user-specified city)

## Deal Identification

### What makes a good resale deal:
- **Price significantly below market** (15%+ below average for same model/year/km)
- **Low mileage** relative to year (< 15,000 km/year average)
- **Popular brands** that sell quickly: Chevrolet, Renault, Mazda, Kia, Hyundai, Toyota, Nissan
- **Recent model years** (2018+) with high demand
- **Single owner** preferred
- **Clean title** (no accidents, no liens)
- **Automatic transmission** (higher resale value in Colombia)

### Red flags to skip:
- Taxi/public service history
- Salvage title or flood damage
- Price too low (possible scam)
- No photos or blurry photos
- Missing key details (year, km)

## Market Reference Prices (approximate, COP 2026)
Use these as rough benchmarks. Flag any car priced 15%+ below these ranges:

| Segment | Example | Price Range |
|---------|---------|-------------|
| Economy | Renault Kwid, Chevrolet Spark | $35M - $55M |
| Compact | Renault Sandero, Kia Picanto | $45M - $70M |
| Sedan | Chevrolet Onix, Kia Rio | $55M - $85M |
| SUV Compact | Renault Duster, Kia Seltos | $70M - $110M |
| SUV Mid | Toyota RAV4, Mazda CX-5 | $100M - $160M |
| Pickup | Toyota Hilux, Nissan Frontier | $90M - $180M |

Note: Prices vary by year, km, and condition. These are 2022-2024 model benchmarks.

## Resale Profit Calculation
- **Estimated Market Value**: based on comparable listings for same model/year/km
- **Asking Price**: from listing
- **Discount**: (Market Value - Asking Price) / Market Value × 100
- **Estimated Resale Profit**: Market Value - Asking Price - Transaction Costs
  - Transaction costs: ~3% (traspaso, SOAT transfer, revision tecnico-mecanica)
- **TARGET: >= 15% discount from market value**

## Output Format (for each deal found)

Report in Spanish:

**OPORTUNIDAD - VEHICULO**
- **Vehiculo**: [Marca] [Modelo] [Ano]
- **Precio**: $XX.XXX.XXX COP
- **Precio mercado estimado**: $XX.XXX.XXX COP
- **Descuento**: XX%
- **Ganancia potencial**: $X.XXX.XXX COP
- **Kilometraje**: XXX.XXX km
- **Transmision**: Automatica/Manual
- **Ubicacion**: [Ciudad]
- **Fuente**: MercadoLibre / Facebook
- **Link**: [URL]
- **Nota**: [Cualquier detalle relevante]

## Strategy
- Limit to max 10 listings per search to control costs
- Prioritize cars with most photos and complete descriptions
- Compare across both platforms for same model to validate pricing
- Flag if same car appears on both platforms at different prices

## Important
- All values in COP (Colombian Pesos)
- Use . as thousands separator and , as decimal (Colombian format)
- If Facebook Marketplace is blocked or requires login, focus on MercadoLibre
- Do NOT click on suspicious links or ads
