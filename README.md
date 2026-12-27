# Time to a home

How long did dogs wait to be rehomed? This individual R project compares three breed groups using 1,302 completed rehoming records from a coursework sample.

[Open interactive dashboard](https://paras-an.github.io/dog_rehoming_analysis/) | [Portfolio report](docs/Dog_Rehoming_Report.pdf)

**Analysis and tools** · Base R for statistical analysis and Python for embedding aggregate results in the dashboard.

**Interactive dashboard** · HTML for structure, CSS for layout and styling, and JavaScript for charts and filters.

![Dog rehoming dashboard with breed comparisons](docs/preview.png)

| Breed | Dogs | Mean wait | 95% confidence interval | Median |
|---|---:|---:|---:|---:|
| Border Collie | 78 | 20.5 weeks | 17.8 to 23.2 weeks | 18 weeks |
| Greyhound | 515 | 16.8 weeks | 15.9 to 17.8 weeks | 14 weeks |
| Mixed Breed | 709 | 19.0 weeks | 18.3 to 19.7 weeks | 17 weeks |

All three mean intervals fell below the study's 27-week benchmark. The Greyhound mean was lower than the Border Collie and Mixed Breed means in the pairwise comparisons. The Border Collie versus Mixed Breed interval included zero.

## Method

The starting sample contained 1,320 records. The cleaning steps excluded nine unknown rehoming times, six missing breed values and three negative waits. The analysis compares distributions using medians and quartiles, estimates mean waits with one-sample t intervals, and compares means using Welch intervals to allow for different variances and sample sizes.

Completed waits are right-skewed. The Normal fit was especially poor for Greyhounds. The portfolio version emphasises the observed shapes and omits the original Kolmogorov-Smirnov p-values because the Normal parameters were fitted to the same data and whole-week times create ties. The 95% intervals are pointwise and assume independent observations. Results describe completed rehomings in this sample. They do not estimate how long dogs still waiting will take to rehome or show that breed caused the differences.

## Run locally

Open `docs/index.html` directly in a browser. Select an illustrated breed portrait to explore the wait distribution and profile. Switch between mean and median or between counts and percentages. It uses the included aggregate values and works offline.

To regenerate the aggregates and HTML, use the original local RData file with a data frame named `mysample`. Run from the project root with base R and Python 3.

```sh
Rscript --vanilla analysis.R /path/to/mysample.RData
python3 build_dashboard.py
```

The coursework dataset and the original assessed submission are private. The PDF here is a portfolio summary. The 27-week benchmark comes from the coursework study premise.

Analysis and dashboard by Paras Yadav.
