#!/usr/bin/env python3
import os
import matplotlib.pyplot as plt
import numpy as np

# Set standard styles for academic/professional graphs
plt.rcParams['font.family'] = 'sans-serif'
plt.rcParams['font.sans-serif'] = ['DejaVu Sans', 'Arial', 'Helvetica']
plt.rcParams['axes.edgecolor'] = '#cccccc'
plt.rcParams['axes.linewidth'] = 0.8
plt.rcParams['grid.color'] = '#eeeeee'
plt.rcParams['grid.linewidth'] = 0.5

# Data for Requests Per Second (RPS)
labels = ['HTTP (Port 8080 vs 8088)', 'HTTPS (Port 8443 vs 8444)']
unikraft_rps = [921.57, 875.59]
ubuntu_rps = [296.65, 289.40]

x = np.arange(len(labels))
width = 0.35

# Plot 1: Requests Per Second Comparison
fig, ax = plt.subplots(figsize=(8, 5))
rects1 = ax.bar(x - width/2, unikraft_rps, width, label='Unikraft NGINX', color='#10b981', edgecolor='#059669', linewidth=1.2, zorder=3)
rects2 = ax.bar(x + width/2, ubuntu_rps, width, label='Ubuntu NGINX Baseline', color='#f97316', edgecolor='#ea580c', linewidth=1.2, zorder=3)

ax.set_ylabel('Requests per Second (Higher is Better)', fontsize=11, fontweight='semibold', labelpad=10)
ax.set_title('Throughput Performance: Unikraft vs. Ubuntu Baseline', fontsize=13, fontweight='bold', pad=15)
ax.set_xticks(x)
ax.set_xticklabels(labels, fontsize=10, fontweight='semibold')
ax.legend(frameon=True, facecolor='#ffffff', edgecolor='#cccccc', loc='upper right')
ax.grid(True, axis='y', linestyle='--', zorder=0)

# Add values above bars
def autolabel(rects):
    for rect in rects:
        height = rect.get_height()
        ax.annotate(f'{height:.2f}',
                    xy=(rect.get_x() + rect.get_width() / 2, height),
                    xytext=(0, 3),  # 3 points vertical offset
                    textcoords="offset points",
                    ha='center', va='bottom', fontsize=9, fontweight='semibold')

autolabel(rects1)
autolabel(rects2)

plt.tight_layout()
os.makedirs('docs/images', exist_ok=True)
plt.savefig('docs/images/benchmark_rps.png', dpi=300, bbox_inches='tight')
plt.close()

# Data for Average Latency (ms)
unikraft_latency = [112.95, 54.02]
ubuntu_latency = [331.21, 170.48]

# Plot 2: Average Latency Comparison
fig, ax = plt.subplots(figsize=(8, 5))
rects1 = ax.bar(x - width/2, unikraft_latency, width, label='Unikraft NGINX', color='#06b6d4', edgecolor='#0891b2', linewidth=1.2, zorder=3)
rects2 = ax.bar(x + width/2, ubuntu_latency, width, label='Ubuntu NGINX Baseline', color='#77216f', edgecolor='#5c1655', linewidth=1.2, zorder=3)

ax.set_ylabel('Average Latency in ms (Lower is Better)', fontsize=11, fontweight='semibold', labelpad=10)
ax.set_title('Latency Comparison: Unikraft vs. Ubuntu Baseline', fontsize=13, fontweight='bold', pad=15)
ax.set_xticks(x)
ax.set_xticklabels(labels, fontsize=10, fontweight='semibold')
ax.legend(frameon=True, facecolor='#ffffff', edgecolor='#cccccc', loc='upper right')
ax.grid(True, axis='y', linestyle='--', zorder=0)

autolabel(rects1)
autolabel(rects2)

plt.tight_layout()
plt.savefig('docs/images/benchmark_latency.png', dpi=300, bbox_inches='tight')
plt.close()

print("Charts successfully generated and saved to docs/images/")
