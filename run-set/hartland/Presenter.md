# Hartland CZ · Presenter notes and approved pilot narratives

Offline rehearsal • simulated pilot • 2024–2025

[Story sheets, presenter guides, SQL and pandas notebooks](stories/index.html)

Open `Hartland.html` locally. No server, login or download is needed. It has nine scenes and uses only pilot aggregates. This is a standalone reconstruction from the packaged CSVs. It does not use a deployed Hartland model or a live agent. All companies, purchases and business events shown here belong to the simulation. The approved rehearsal narratives leave the original stories and thresholds intact.

## Approved opening demo · The Chrudim receipt investigation

**0:00 · Chrudim investigation → Daily counts**

“Quality received 197 complaints in October, 242 in November and 214 in December. November looks unusually busy. Was it a difficult month or a particularly difficult day?”

Point to 26 November with 43 complaints and 27 November with eight. There were 51 over the two days. The rest of the month averaged 6.8 per day.

**0:40 · Shipment links**

“Can we see which product was involved? Forty complaints have both a shipment and a SKU. All forty concern dried soups. The delivery points span five Czech administrative regions (kraje). The other eleven stay outside this trace.”

In Czech: „Kterých výrobků se týkají stížnosti z 26. a 27. listopadu a u kolika z nich známe zásilku?“

**1:20 · Receipts**

“The linked product is Harsoup Hovězí, sáček 4 porce. Follow those forty shipments back through the simulated stock movements at Modřice. All forty lead to the same incoming receipt from Harsoup Chrudim on 6 November. One also touches stock received on 9 October. How many complaints do we have now?”

Pause. Select **4 · Count once**. The answer is still **40**. There are 41 complaint-to-receipt links. This is why a simple count after joining the records would be wrong.

**2:10 · Decision**

“Which receiving record should Quality investigate first? Start with 6 November. For the one shipment that used both receipts, request both batch records. We still need the inspection history before assigning a cause.”

In Czech: „Kterou příjemku má oddělení kvality prověřit jako první a proč jedna zásilka vyžaduje kontrolu dvou příjemek?“

**Optional second act · Promotion targets → Cup soups**

“Forty-four of 49 eligible promotions with known outcomes met their demand target. What does a miss look like? Back-to-school cup soups grew 17.80% against an 18% target, just 0.20 percentage points short. Would that change your decision to repeat the offer?”

This is pre-pricing demand in the simulator. No claim about sales, profit or causation follows from it. The complaint and promotion examples are independent.

## Approved S1–S6 route · Six questions for the business

After Chrudim, use **Next** to take the questions in order. For a shorter rehearsal, select **Promotion targets** and then **Cup soups**. Select **Stock** or **Refunds** for a separate follow-up. **Start again** on Refunds resets all selections.

| Scene | Action | Ask the audience |
|---|---|---|
| S1 · Seasonality | Compare Prémiové polévky and Profi gastro in the selector. | “Would you raise winter stock for both lines?” |
| S2 · TV offers | Select Premium, then Other. Keep the eight TV rows with unknown outcomes separate. | “Which offers would you match before drawing a conclusion about TV?” |
| S3 · Sales visits | Switch from January to June. Compare the shares alongside the counts. | “Did the share of visits with a same-day order change much?” |
| S4 · Store mix | Select Transport hub, Village and High street in turn. Point out ties. | “Would you put the same product first in all three locations?” |
| S5 · Display loans | Select All loans, then Outstanding. Separate later returns from missing dates. | “Which records should we follow up before assuming a display is lost?” |
| S6 · Promotion targets | Compare Premium soups with Cup soups. Use the selector for other eligible promotions with known results. | “Would you repeat the offer that missed by just 0.20 percentage points?” |

## Evidence and wording

The scenes use precomputed pilot aggregates. The limitations below describe what the evidence can support. Counts use the pilot unless explicitly labelled history.

| Finding or limitation | Presenter wording |
|---|---|
| A-15 · Approved pilot walkthrough. The five regions describe the delivery points. The trace cannot establish how the problem spread. The FIFO trace is simulated and one shipment draws from two receipts. | “Forty dried-soup complaints across five Czech kraje share the 6 November receipt at Modřice. Quality has a lead to investigate.” |
| S1 · Three of ten non-decaf lines fall below the proposed winter/summer ratio of 1.25. Instant noodles are at 1.207, Profi káva at 0.948 and Profi gastro at 0.819. | “Different lines call for different winter plans. Premium soup orders average 3.20 times their summer level, while Profi gastro is at 0.82 times its summer level.” |
| S2 · Available promotion totals cannot prove an affluence effect or a causal TV effect. The simulated baseline differs from an eight-week historical comparison. | “Across 16 uniquely matched TV-supported promotions with known results, average simulated uplift is 148.7% for ten premium offers and 70.7% for six others. Offer mix can also explain some of the difference.” |
| S3 · Linked sales visits allow a comparison without hidden skill labels or personnel rankings. | “In January 2025, 3,569 of 7,100 customer sales visits had a linked same-day order. In June, 3,461 of 6,986 did. Both months were close to one in two.” |
| S4 · The three predicted leaders hold in the selected store cohort. Ties and exceptions exist. No five-cluster fit has been demonstrated. | “Coffee mixes lead at 274 of 276 transport-hub stores. Dried soups lead at 1,351 of 1,403 village stores. Gold leads at 900 of 915 high-street stores.” |
| S5 · The loan file contains 30 later return dates beyond the pilot cutoff. Another 165 have no date. Investment returns and allocation work are held. | “Of 429 Harcafé floor-display loans issued in 2025, 234 were recorded as returned by year-end. Their median duration was 122 days. The other 195 were outstanding at cutoff.” |
| S6 · 27 calendar rows have unknown status. Target attainment cannot establish forecast accuracy, discount efficiency or profit. | “We can assess 49 eligible promotions with known outcomes. Forty-four met target. Cup soups missed by only 0.20 percentage points.” |
| Campaigns · The older measure says recorded spend. Its row-level maximum understates a campaign total. Costs and spend copies describe the same purchases. | “The premium soup campaign has CZK 928,390 of simulated media purchases against a CZK 3.5 million budget. TV accounts for CZK 840,000.” |
| Stock · Approved. On 4 April the snapshot shows stock again, while the episode closes on 5 April. A zero forecast does not give a usable coverage estimate. | “The Modřice snapshot for Gold 200 g moved from zero on 1 April to 29.69 days of cover on 4 April, then 47.57 days on 5 April. The shortage counter recorded 1,059 lines. The recorded episode ends on 5 April. The count alone cannot establish lost sales.” |
| Refunds · Approved. Request type does not establish physical fulfilment. IDs may be absent, and the model has no direct links to the two projected documents. Payment date stands in for application date. | “What status is recorded on the request lines? Of 1,738 exchange lines, 1,720 are marked paid, nine open and nine zero-value. Those statuses alone cannot establish the payment history. A replacement shipment would need separate evidence.” |
| Finance cutoff · All 17 lines marked open have an issue date of 31 December. Historical exposure and dated limits are incomplete. | “We can show request lines marked open at the cutoff. We cannot yet report the customer’s remaining credit capacity or a later settlement.” |
| Complaints · Neither high-severity routing nor a distinct billing category appeared in the earlier roster check. | “We can show who received the recorded quality complaints and how the evidence links to deliveries. Escalations are outside this example.” |

## Technical boundaries and filters

- **Investigation.** Count complaint records with kind quality. The linked subset requires shipment ID and SKU. Join to delivery point and district for the five regions. Join simulated FIFO movements by shipment and SKU. Deduplicate complaint–receipt pairs. The 40 linked shipment/SKU keys were distinct. The independent history run has its own 40 linked complaints on 19–22 November 2025. Never mix the two runs.
- **Seasonality.** Use 2024–25 ordered cases from recorded order lines grouped by Monday and product line. Compare ISO weeks 45–52 and 1–8 against 27–33. The quoted window includes 29–31 December 2025 as a partial week. The card rounds the three-decimal SQL ratio to two places. For Espresso that displays 1.55×, while rounding the original averages’ ratio directly gives 1.54×. No weather or causal test is implied.
- **Campaigns.** For S2, filter to TV-supported campaigns and group by the product line’s premium flag. Average one uplift per uniquely matched eligible promotion. Eight TV rows have unknown status. The result gives no distinct promotion count for those rows. Sum media purchases once, keyed by campaign, month and medium. The sample campaign is KP-2025-10-PREMIUM-11. The near miss is KP-2025-08-KELIMKY-SKOLA. Demand, ordered cases and booked revenue are separate measures.
- **Visits and stores.** S3 uses sales visits with a customer and an order linked by visit ID, same customer, same day and visit source. S4 uses small-retail stores with one customer link and positive 2025 ordered volume. Ties stay in denominators. S5 counts loan records for STO-HARCAFE. The median covers returned loans only.
