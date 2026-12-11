# Usisa research report

Run the API and report from the `research/` directory:

```powershell
python -m pip install -r requirements.txt
python -m uvicorn api:app --reload
```

Open `http://127.0.0.1:8000` to view the report, or `http://127.0.0.1:8000/docs` for the interactive API documentation. The report loads its aggregate data from `/api/v1/aggregates`; if the API is unavailable, the explorer displays a startup/error message instead of silently using stale data.

The API derives aggregates from `data/engineered_features.csv`. It exposes monthly/category counts and text-eligibility-aware indicator totals, not SMS text, sender identifiers, or message-level records. See the repository README for all endpoints and their intended use. The API is a local research/demo service, not a live threat feed.

`index.html` contains the report content, `style.css` the design, `script.js` the API-backed interactions, and `config.js` the dataset-selection labels and researcher-defined ratings. The figures are exported from the completed EDA. The report can be printed using the header button.


## Where the research data appears

### Web report · Scam Intelligence Explorer

The explorer requests monthly and category aggregates from FastAPI. When the response is ready, the report renders the charts and builds the year and category filters from those rows. Changing a filter updates the counts and pattern bars in the browser.

```js
const response = await fetch('/api/v1/aggregates');
if (!response.ok) {
  throw new Error(`API request failed with HTTP ${response.status}`);
}
const payload = await response.json();
```

[Screenshot of the API-backed explorer](assets/api-explorer-2024.png) with **2024** and **Spam** selected. The live report loaded 211 monthly/category aggregate rows and shows 449 SMS in this selection.

![Usisa report connected to the research API and showing 449 spam messages for 2024 with indicator rates](assets/api-explorer-2024.png)

[Report JavaScript](script.js) · [FastAPI endpoint](../api.py)

### Flutter · Learn → SMS research insights

The Learn card opens the native screen. The screen filters the bundled aggregates by year so the monthly counts and pattern examples work offline.

```dart
onTap: () => _open(context, const SmsResearchScreen()),
```

```dart
final months = smsResearchMonths
    .where((month) => month.year == _year)
    .toList();
```

[Learn card](../../lib/features/learn/learn_screen.dart) · [Insights screen](../../lib/features/learn/sms_research_screen.dart) · [Data export script](../analysis/export_app_insights.py)
