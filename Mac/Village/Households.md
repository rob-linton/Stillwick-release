# Stage 11 · At the kitchen table

Follow Taro on the river. The [fisher](DailyRounds.swift) has no fixed wage. Landing a catch at the fruit stall earns the family two credits. An empty net brings in nothing. The next order at the door depends on what remains in the purse. A neighbour with provisions to spare can bring a portion over. Look in the two residents’ journal pages to see what changed hands.

## Where the money goes

[Family accounts](HouseAccount.swift) follow the living residents and the home assigned to each by the [family register](Generations/README.md). Eighteen founders share fifteen purses. These are separate from the eight [market accounts](Households.swift) with 64 coins between them. The bakery counter keeps its float and reserved orders when a new baker takes over. The baker keeps personal savings after retirement.

The [co-operative](HouseholdEconomy.swift) starts with 384 household credits, four per resident in the family purses and the rest in the wage fund. Each family opens with a breakfast per person and a supper for everyone without a market seat. An upgrade opens these balances at the saved tick. It leaves the old tills and every pending delivery intact. No household receives back pay for dates before the upgrade.

| Watched time | What happens |
| --- | --- |
| Midnight | [Moves](HouseMoves.swift) follow weddings, new carers, coming of age, arrivals and deaths. A joint purse and pantry divide equally, with odd units assigned in register order. The heir recorded for a resident’s keepsakes receives their share of the savings and food. A departing traveller redeems credits and takes provisions. An arriving adult can draw three credits from the fund. |
| 06:30 | [Base pay](HouseWork.swift) varies by occupation. A retired resident receives one credit, a carpenter three. A child shares the family purse. Savings above nine credits per member go back to the fund before pay. An adult living independently can send a credit to a parent or former carer with little left. |
| Morning order | [Dry provisions](HouseProvision.swift) cost one credit each. The co-operative visits each household for today’s meals before a second round for reserves. First place rotates between homes. The boat can supply more in autumn and less in winter. A cart still awaiting repair reduces the load by three. In winter a family can spend a credit on fuel if it can cover today’s shortfall. |
| 07:30 | Everyone eats breakfast from home supplies. |
| During the day | Successful work includes landing fish, baking, delivering letters, harvesting, extra production shifts and repairing the wagon. Each earns a bonus from the common fund. Unfulfilled orders earn nothing. A [neighbour’s gift](Reciprocity.swift) can move one real portion between two homes at a scheduled handover. Protect tomorrow’s breakfast and outstanding family suppers first. |
| 19:30 | Count only the increase in the [market meal total](Market.swift). The family pantries supply everyone else. An emergency delivery covers a missing portion at breakfast or supper. The ledger counts this assistance separately. |

Household credits never buy the same order twice. Dry provisions enter through the co-operative order and emergency supply, independently of the grain booked on the cart. The boat capacity, pay scales and credit amounts are tuning choices. Families share their spending decisions through rules. The local model can influence offers of food among eligible neighbours. It cannot issue money or move stock.

## Checks

[The ledger](HouseChecks.swift) reconciles purse balances with the common fund, and all provisions supplied with portions still held, eaten or taken away. It checks each resident against the current home and each transfer against the saved clock. Twelve recent transfers travel with the snapshot. The companion and saver use the same half-hour settlements. A Generations page turn updates family membership once. A week away from the Mac earns no wages and consumes no meals.

Run the [focused checks](../Tests/Stage11/HouseTests.swift) on Apple silicon from the repository root.

```sh
mkdir -p Build/Stage11/House
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
    -parse-as-library -whole-module-optimization -O \
    Mac/Shared/StreetPanel.swift Mac/Routes/StreetTimes.swift \
    Mac/Village/{,Generations/}*.swift Mac/Tests/Stage11/House*.swift \
    -o Build/Stage11/House/tests
Build/Stage11/House/tests
```

The opening checks cover pay on landing, a repeat gift after reopening, six damaged ledgers, different seasonal capacities and a broken cart. Three upgrades straddle supper. The [long replay](../Tests/Stage11/HouseGenerations.swift) follows a village in Generations for 200 years, checks both meal totals every half hour, verifies wedding accounts, heirs and support and reopens the household snapshot at each midnight. These are headless checks of the simulation. They do not measure power or the recognisability of the scene.
