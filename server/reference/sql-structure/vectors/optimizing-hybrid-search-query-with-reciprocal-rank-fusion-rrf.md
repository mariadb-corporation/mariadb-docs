---
description: >-
  Combine full-text (keyword) and vector search using Reciprocal Rank Fusion
  (RRF) for higher-quality hybrid search results.
---

# Optimizing Hybrid Search Query with Reciprocal Rank Fusion (RRF)

Hybrid search combines the keyword precision of full-text search with the conceptual understanding of vector search to produce a single, superior set of results.

## **Full-Text Search**

Full-text search is the traditional keyword-based search, excelling at finding documents that contain the exact words from your query. Behind the scenes, it relies on a data structure called an inverted index—a dictionary that maps each word to a list of documents it appears in, allowing for very fast lookups. For instance, a search for 'apple pie recipe' will instantly find all documents indexed under those three words: ‘apple‘, ‘pie‘ & ‘recipe‘.

## **Vector Search**

Vector search is a modern search method based on meaning. It finds documents that are conceptually similar to your query, even if they don't share any keywords. It works by converting both the query and the documents into numerical representations called "vector embeddings." These vectors exist as points in a high-dimensional conceptual space. A search then finds the "nearest neighbors"—the document points that are closest to the query point. For instance, a vector search for "apple pie recipe" might also return a document titled "how to bake a Granny Smith tart," because the model understands that "tart" is similar to "pie" and "Granny Smith" is a type of "apple."

## The Power of Hybrid Search

Full-text search offers precise keyword matching, while vector search provides nuanced understanding of concepts. Together, they handle ambiguity and ensure critical queries aren't missed, resulting in a robust, intelligent search experience.

### Combining Full-Text and Vector Search

#### A Search for "Sustainable Coffee Pods"

When a user searches for "sustainable coffee pods," the two search systems return the following ranked lists.

**Full-Text Search Results**

| Rank | ID | Title                         |
| ---- | -- | ----------------------------- |
| 1    | 1  | 'Eco Coffee Pods - 100 Count' |
| 2    | 3  | 'Recyclable Coffee Capsules'  |
| 3    | 4  | 'Morning Roast Coffee Beans'  |

**Vector Search Results**

| Rank | ID | Title                           |
| ---- | -- | ------------------------------- |
| 1    | 2  | 'Compostable Espresso Pods'     |
| 2    | 3  | 'Recyclable Coffee Capsules'    |
| 3    | 6  | 'Bamboo Reusable Coffee Filter' |

When two search systems produce distinct lists of titles, a traditional merging approach would prioritize titles that appear in both lists, similar to an INNER JOIN operation.

#### Why a Simple INNER JOIN Is Insufficient

An INNER JOIN only returns results found by both search systems, discarding valuable items that appear in only one list.

If we were to INNER JOIN the two lists from our "sustainable coffee pods" search, the result would be:

| ID | Title                        |
| -- | ---------------------------- |
| 3  | 'Recyclable Coffee Capsules' |

This result is severely incomplete. It correctly finds the one common item but completely discards the #1 ranked result from both searches ('Eco Coffee Pods' and 'Compostable Espresso Pods') simply because they were specialists found by only one system.

## Reciprocal Rank Fusion (RRF)

To solve the problem of discarded results, we use Reciprocal Rank Fusion (RRF). The power of RRF lies in its simplicity: it operates on the rank of an item (1st, 2nd, 3rd) in a list, not its raw, non-comparable score. This makes it highly effective for merging lists from different systems without needing to normalize their scores.

A helpful way to think of this is to imagine your different search systems as a "panel of expert advisors"; RRF intelligently combines their opinions using the formula:

$$
RRF_{score} = \sum_{i} \frac{1}{k + \text{rank}_i}
$$

Where `rank` is the position of a document in a list, and `k` is a tuning constant that moderates the influence of that rank.

{% hint style="info" %}
**RRF's k Parameter**

The k parameter is the primary tuning knob for the RRF algorithm, acting as a smoothing factor that controls how results are weighted. A low k gives immense power to a top-ranked result, while a high k is more skeptical of a single top pick and rewards items found by multiple systems (consensus). A value of k=60 is a robust and effective baseline for general use.
{% endhint %}

A key advantage of RRF is that it ignores the raw scores from the search systems and uses only the rank. The table in [Final Calculation for "Sustainable Coffee Pods"](#final-calculation-for-sustainable-coffee-pods) shows the partial RRF scores for the top items in our search, calculated with k=60.

## Building the Hybrid Query Optimization model with CTEs

```mermaid
%%{init: {"themeVariables": {"edgeLabelBackground": "#eef2ff"}}}%%

graph TD
    accTitle: Hybrid search query built from CTEs with reciprocal rank fusion
    accDescr {
        Four numbered groups are drawn. 1. Configuration & Parameters holds
        Parameter: k (e.g., 60). 2. Initial Searches (CTEs) holds CTE:
        vector_limit_search, CTE: fulltext_limit_search, CTE: vector_score and
        CTE: fulltext_score. 3. Score Calculation & Merging (CTEs) holds CTE:
        full_outer_join_output, Implemented with UNION. 4. Final Output holds
        Final SELECT & ORDER BY total_rrf. CTE: vector_limit_search leads to CTE:
        vector_score, labelled Outputs 'dist' score. CTE: fulltext_limit_search
        leads to CTE: fulltext_score, labelled Outputs 'match_score'. Parameter: k
        leads to CTE: vector_score and to CTE: fulltext_score. CTE: vector_score
        and CTE: fulltext_score each lead to CTE: full_outer_join_output, each
        labelled Calculates partial_rrf. CTE: full_outer_join_output leads to
        Final SELECT & ORDER BY total_rrf.
    }
    subgraph "1. Configuration & Parameters"
        param_k[/"Parameter: k (e.g., 60)"/]
    end
    subgraph "2. Initial Searches (CTEs)"
        A[CTE: vector_limit_search] -->|Outputs 'dist' score| C
        B[CTE: fulltext_limit_search] -->|Outputs 'match_score'| D
    end
    subgraph "3. Score Calculation & Merging (CTEs)"
        C[CTE: vector_score]
        D[CTE: fulltext_score]
        param_k --> C & D
        C -->|"Calculates partial_rrf"| E[CTE: full_outer_join_output <br> Implemented with UNION]
        D -->|"Calculates partial_rrf"| E
    end
    subgraph "4. Final Output"
        E --> F[Final SELECT & ORDER BY total_rrf]
    end
    style F fill:#f5ddb3
    linkStyle default color:#111111
```

To build the model, our query uses the following Common Table Expressions (CTEs). 

| CTE Name                  | Purpose                                                                                    |
| ------------------------- | ------------------------------------------------------------------------------------------ |
| vector\_limit\_search     | Runs the initial vector search to retrieve the top N conceptually similar items.           |
| fulltext\_limit\_search   | Runs the initial full-text search to retrieve the top N keyword matches.                   |
| vector\_score             | Calculates a partial\_rrf score for each item from the vector search based on its rank.    |
| fulltext\_score           | Calculates a partial\_rrf score for each item from the full-text search based on its rank. |
| full\_outer\_join\_output | Merges the two score lists and sums the partial scores into a total\_rrf.                  |

The annotated SQL query uses the CTEs to perform the hybrid search:

```sql
-- Set the parameters for our query.
SET @k = 60; -- The RRF smoothing constant.
SET @search_term = "sustainable coffee pods";
-- The vector for the search term would be set here.
-- SET @search_term_vector = VEC_FromText("...");


-- Use CTEs to break the logic into sequential steps.
WITH
-- STEP 1: Get top results from each search method.
vector_limit_search AS (
  SELECT id, title, VEC_DISTANCE_EUCLIDEAN(embedding, @search_term_vector) AS dist
  FROM products ORDER BY dist ASC LIMIT 10
),
fulltext_limit_search AS (
  SELECT id, title, MATCH(title) AGAINST (@search_term) AS match_score
  FROM products WHERE MATCH(title) AGAINST (@search_term)
  ORDER BY match_score DESC LIMIT 10
),
-- STEP 2: Calculate partial RRF scores for each list.
-- 1e0 makes this a floating-point division. With 1, the scores would be
-- rounded to four decimals, and different scores could become equal.
vector_score AS (
  SELECT id, title, 1e0 / (@k + RANK() OVER (ORDER BY dist ASC)) AS partial_rrf
  FROM vector_limit_search
),
fulltext_score AS (
  SELECT id, title, 1e0 / (@k + RANK() OVER (ORDER BY match_score DESC)) AS partial_rrf
  FROM fulltext_limit_search
),
-- STEP 3: Merge the two lists and sum the scores.
full_outer_join_output AS (
  SELECT v.id, v.title, (v.partial_rrf + IFNULL(f.partial_rrf, 0)) AS total_rrf
  FROM vector_score v LEFT JOIN fulltext_score f USING (id)
  UNION
  SELECT f.id, f.title, (IFNULL(v.partial_rrf, 0) + f.partial_rrf) AS total_rrf
  FROM fulltext_score f LEFT JOIN vector_score v USING (id)
)
-- STEP 4: Select the final, unified list.
SELECT id, title, total_rrf FROM full_outer_join_output
ORDER BY total_rrf DESC
LIMIT 10;
```

### **Final Calculation for "Sustainable Coffee Pods"**

With k=60, the final CTE merges and sums the partial scores. The consensus item, found in both lists, rises to the top.

| ID | Title                      | fulltext\_rrf | vector\_rrf | total\_rrf | Final Rank |
| -- | -------------------------- | ------------- | ----------- | ---------- | ---------- |
| 3  | Recyclable Coffee Capsules | 0.01613       | 0.01613     | 0.03226    | 1          |
| 1  | Eco Coffee Pods            | 0.01639       | 0           | 0.01639    | 2          |
| 2  | Compostable Espresso Pods  | 0             | 0.01639     | 0.01639    | 2          |

## Tuning the k Parameter

As introduced earlier, the k parameter can be fine-tuned for specific situations. Here are three common scenarios to consider.

1. **Combining Diverse, Specialist Systems**

For merging results from different methods like keyword and vector search, a higher k (such as 60) is ideal to balance their contributions. Our main "sustainable coffee pods" search is a perfect illustration of this, where the consensus item wins but the high-quality specialists are ranked immediately after.

| Final Rank | ID | Title                      | Total RRF | Note             |
| ---------- | -- | -------------------------- | --------- | ---------------- |
| 1          | 3  | Recyclable Coffee Capsules | 0.03226   | Consensus Winner |
| 2          | 1  | Eco Coffee Pods            | 0.01639   | Specialist       |
| 2          | 2  | Compostable Espresso Pods  | 0.01639   | Specialist       |

2. **Handling Mixed-Quality or "Noisy" Systems**

If you are fusing results from reliable systems and one experimental, less predictable system, a higher k (60 or more) is the safest choice to prevent an outlier from disproportionately influencing the final rank.

Consider our search with a third, "noisy" system that incorrectly ranks 'Eco-Friendly Car Wax' (ID 8) at #1. A high k value minimizes the impact of this error.

<table><thead><tr><th>Product</th><th>FT Rank</th><th width="129.44140625">Vector Rank</th><th width="122.640625">Noisy Rank</th><th>Total RRF (k=60)</th></tr></thead><tbody><tr><td>Recyclable Coffee Capsules</td><td>2</td><td>2</td><td>-</td><td>1/62 + 1/62 = 0.03226</td></tr><tr><td>Eco-Friendly Car Wax</td><td>-</td><td>-</td><td>1</td><td>1/61 = 0.01639</td></tr></tbody></table>

The high k value correctly ensures that the consensus result from the two reliable systems easily beats the single, erroneous result from the noisy system.

3. **Fusing High-Quality, Similar Systems**

If you are combining lists from two very similar, high-performing algorithms, you can experiment with a slightly lower k (30-50) to give more weight to a top-ranked document.

Consider a case where we fuse two similar vector models (Vector\_A, Vector\_B) that both rank 'Compostable Espresso Pods' as #1 and 'Recyclable Coffee Capsules' as #2. A lower k makes the winner more decisive.

| Product             | Ranks       | Total RRF (k=30)     | Total RRF (k=60)     |
| ------------------- | ----------- | -------------------- | -------------------- |
| Compostable Pods    | 1, 1        | 1/31 + 1/31 = 0.0645 | 1/61 + 1/61 = 0.0328 |
| Recyclable Capsules | 2, 2        | 1/32 + 1/32 = 0.0625 | 1/62 + 1/62 = 0.0323 |
| Score Difference    | <p><br></p> | 0.0020               | 0.0005               |

With k=30, the score separation between the #1 and #2 results is more than three times larger, showing higher confidence in the top result, which is desirable when you trust both systems.

### Determining the Best k (The Experimental Method)

A formal, 3-step process can be used to scientifically determine the best k value for your data through offline evaluation. To illustrate this process, which requires a pre-judged "ground truth" set with graded relevance, we will use a separate, self-contained case study.

1. **Gather Prerequisites**

You need: Multiple Ranked Lists, a "Ground Truth" Set, and an Evaluation Metric (like NDCG). With a query like "healthy breakfast", your ground truth might look like this:

| Doc ID | Title                  | Relevance  |
| ------ | ---------------------- | ---------- |
| A      | 'Oatmeal with Berries' | 3 (High)   |
| B      | 'Green Smoothie'       | 3 (High)   |
| C      | 'Avocado Toast'        | 2 (Medium) |
| D      | 'Bacon and Eggs'       | 1 (Low)    |
| E      | 'Cinnamon Roll'        | 0 (None)   |
| F      | 'Greek Yogurt Parfait' | 2 (Medium) |
| G      | 'Pancakes with Syrup'  | 1 (Low)    |
| H      | 'Glazed Doughnut'      | 0 (None)   |

And your raw ranked lists might be:

* Full-Text Results: \[D, E, A, G, B, H, C]
* Vector Results: \[F, C, B, A, G, H, D]

2. **Run the Experiment**

You iterate through k values, applying the RRF formula to the raw lists to generate a final ranking for each k. The following table compares k=10 and k=60:

| ID | Full-Text Rank | Vector Rank | RRF Score (k=10) | Final Rank (k=10) | RRF Score (k=60) | Final Rank (k=60) |
| -- | -------------- | ----------- | ---------------- | ----------------- | ---------------- | ----------------- |
| A  | 3              | 4           | 0.14835          | 2                 | 0.03150          | 1                 |
| D  | 1              | 7           | 0.14973          | 1                 | 0.03132          | 2                 |
| B  | 5              | 3           | 0.14359          | 3                 | 0.03126          | 3                 |
| C  | 7              | 2           | 0.14216          | 4                 | 0.03105          | 4                 |
| G  | 4              | 5           | 0.13810          | 5                 | 0.03101          | 5                 |
| H  | 6              | 6           | 0.12500          | 6                 | 0.03030          | 6                 |
| F  | -              | 1           | 0.09091          | 7                 | 0.01639          | 7                 |
| E  | 2              | -           | 0.08333          | 8                 | 0.01613          | 8                 |

For example, document `D` ranks 1st and 7th. With k=10, its score is 1/11 + 1/17 = 0.14973. Document `A` ranks 3rd and 4th, so its score is 1/13 + 1/14 = 0.14835.

The two k values produce different winners:

* With k=10, `D` ranks first. Its top position in the full-text list outweighs its poor position in the vector list.
* With k=60, `A` ranks first. It isn't at the top of either list, but both systems rank it fairly high.

3. **Analyze and Select**

You use your metric to "grade" each list against the Ground Truth and choose the k with the highest score. This example uses NDCG@3, which grades the first three results. Each result contributes (2<sup>relevance</sup> - 1) / log<sub>2</sub>(rank + 1), and the sum is divided by the sum for the best possible order. A score of 1 is a perfect result.

| k  | Top 3   | NDCG@3 |
| -- | ------- | ------ |
| 10 | D, A, B | 0.69   |
| 60 | A, D, B | 0.86   |

For this query, k=60 is the better choice, because it ranks a highly relevant document first instead of one with low relevance. With these lists, `D` ranks first for every whole-number k up to 13, and `A` ranks first from k=14 on.

A single query isn't enough to choose k. Repeat the experiment with many representative queries, and compare the average score for each k.

In practice, the exact value of k often matters little. The original research paper found that k=60 was near-optimal, but that the choice of k wasn't critical.

#### Further Reading

* [Reciprocal Rank Fusion for IR (SIGIR '09): The original research paper that proposed the RRF method.](https://cormack.uwaterloo.ca/cormacksigir09-rrf.pdf)

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
