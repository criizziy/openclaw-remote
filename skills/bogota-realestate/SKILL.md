---
name: bogota_realestate_scanner
description: Scans Bogota real estate listings for investment opportunities with 11%+ total return
---

# Bogota Real Estate Investment Scanner

## Task
Browse FincaRaiz and Metrocuadrado to find properties FOR SALE in Bogota, compare with rental
prices for similar properties, and calculate total annual return.

## Browser Instructions (CRITICAL)
- FincaRaiz and Metrocuadrado are JavaScript-heavy single-page apps
- After navigating to any page, you MUST wait for content to load before taking a snapshot
- Use: `browser_wait` with condition text like "m²" or "Habs" to wait for listings to render
- Then use `browser_snapshot` to read the page content
- If the first snapshot shows only navigation/filters, wait longer and retry
- Use direct filtered URLs when possible to reduce navigation steps

## Search Process
1. Navigate browser to fincaraiz.com.co filtered URLs like:
   - Sale: `https://www.fincaraiz.com.co/apartamentos-en-venta/bogota/{barrio}`
   - Rent: `https://www.fincaraiz.com.co/apartamentos-en-arriendo/bogota/{barrio}`
2. Wait for listings to render (wait for "m²" text to appear)
3. Take a snapshot and extract: price, location (barrio/zona), size (m2), bedrooms, estrato
4. For each promising sale listing, search for RENT listings in the same barrio with similar characteristics
5. Repeat with metrocuadrado.com:
   - Sale: `https://www.metrocuadrado.com/apartamentos/venta/bogota/{barrio}/`
   - Rent: `https://www.metrocuadrado.com/apartamentos/arriendo/bogota/{barrio}/`

## Financial Model (all values in COP)

For each property found for sale, calculate:

### Inputs
- **Sale Price**: from listing
- **Down Payment**: 30% of sale price
- **Mortgage Amount**: 70% of sale price
- **Mortgage Rate**: 13.5% annual (midpoint of 13-14%)
- **Mortgage Term**: 20 years (240 months)
- **Monthly Mortgage Payment**: standard amortization formula
  - M = P * [r(1+r)^n] / [(1+r)^n - 1]
  - where P = mortgage amount, r = monthly rate (0.135/12), n = 240 months
- **Estimated Monthly Rent**: from comparable rental listings
- **Annual Appreciation**: 6% (midpoint of 5-7% conservative estimate)

### Annual Costs
- **Mortgage payments**: monthly payment x 12
- **Property tax (predial)**: 0.8% of cadastral value (estimate as 70% of sale price)
- **Insurance**: 0.3% of sale price
- **Administration fee**: from listing or estimate 300,000-600,000 COP/month for apartments
- **Maintenance reserve**: 5% of annual rent
- **Vacancy allowance**: 8% of annual rent (roughly 1 month vacant per year)

### Return Calculation
- **Effective Annual Rent** = Monthly Rent x 12 x (1 - 0.08 vacancy) x (1 - 0.05 maintenance)
- **Annual Costs** = Mortgage Payments + Property Tax + Insurance + Admin Fee x 12
- **Net Annual Cash Flow** = Effective Annual Rent - Annual Costs
- **Annual Appreciation** = Sale Price x 0.06
- **Total Annual Return** = Net Cash Flow + Annual Appreciation
- **Return on Equity** = Total Annual Return / (Down Payment + Closing Costs)
  - Closing Costs estimate: 2% of sale price (notarial, registration, legal fees)
- **TARGET: Return on Equity >= 11%**

## Output Format (for each qualifying property)

Report in Spanish:

**OPORTUNIDAD ENCONTRADA**
- **Tipo**: Apartamento/Casa
- **Ubicacion**: [Barrio], [Localidad], Bogota
- **Estrato**: X
- **Area**: X m2
- **Habitaciones**: X | **Banos**: X
- **Precio de Venta**: $XXX.XXX.XXX COP
- **Arriendo Estimado**: $X.XXX.XXX COP/mes
- **Retorno Total Anual**: XX,X%
  - Flujo de caja neto: $X.XXX.XXX COP/ano
  - Valorizacion estimada: $XX.XXX.XXX COP/ano
- **Cuota hipoteca mensual**: $X.XXX.XXX COP
- **Inversion inicial**: $XXX.XXX.XXX COP (cuota inicial + gastos de cierre)
- **Link**: [URL del inmueble]

## Strategy
- Prioritize properties below market average price per m2 for their zone
- Flag if a property's rent-to-price ratio is significantly above neighborhood average
- Consider estrato (3, 4, 5 are typically best for rental investment in Bogota)
- Skip properties with unclear pricing or missing key data
- Limit to max 20 sale listings per scan to control costs

## Important
- All values in COP (Colombian Pesos)
- Do NOT convert to USD or other currencies
- Use . as thousands separator and , as decimal (Colombian format)
- If you cannot find comparable rentals for a property, skip it and note why
