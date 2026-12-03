# Draws the README charts from the SQL query results in results/.
import os
import pandas as pd
import matplotlib.pyplot as plt

os.makedirs("images", exist_ok=True)
BLUE = "#1a5fc0"

# Chart 1: monthly orders
m = pd.read_csv("results/q2_monthly_orders_revenue.csv")
fig, ax = plt.subplots(figsize=(10, 4))
ax.plot(m["month"], m["orders"], color=BLUE, marker="o")
ax.set_title("Delivered orders per month (Jan 2017 - Aug 2018)")
ax.set_ylabel("Orders")
ax.spines[["top", "right"]].set_visible(False)
plt.xticks(rotation=45, ha="right")
peak = m.loc[m["orders"].idxmax()]
ax.annotate(f"Nov 2017 (Black Friday): {peak['orders']:,} orders",
            xy=(peak["month"], peak["orders"]), xytext=(1, peak["orders"] - 400),
            arrowprops=dict(arrowstyle="->", color="#555555"))
plt.tight_layout()
plt.savefig("images/monthly_orders.png", dpi=150)
plt.close()

# Chart 2: late vs on-time reviews
r = pd.read_csv("results/q5_late_delivery_reviews.csv").sort_values("delivery", ascending=False)
fig, ax = plt.subplots(figsize=(6, 4))
ax.bar(r["delivery"], r["avg_review_score"], color=[BLUE, "#d9534f"])
ax.set_ylim(0, 5.5)
ax.set_ylabel("Average review score (1-5)")
ax.set_title("Review score: on-time vs late deliveries")
ax.spines[["top", "right"]].set_visible(False)
for i, v in enumerate(r["avg_review_score"]):
    ax.text(i, v + 0.1, f"{v:.2f}", ha="center")
plt.tight_layout()
plt.savefig("images/reviews_late_vs_on_time.png", dpi=150)
plt.close()

# Chart 3: top 10 categories by revenue
c = pd.read_csv("results/q3_top_categories.csv").sort_values("product_revenue")
fig, ax = plt.subplots(figsize=(8, 4.5))
ax.barh(c["category"].str.replace("_", " "), c["product_revenue"] / 1e6, color=BLUE)
ax.set_xlabel("Product revenue (million BRL)")
ax.set_title("Top 10 product categories by revenue")
ax.spines[["top", "right"]].set_visible(False)
plt.tight_layout()
plt.savefig("images/top_categories.png", dpi=150)
plt.close()
print("charts saved")
