import matplotlib.pyplot as plt
import pandas as pd

df = pd.read_csv('sim_output.csv')

fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(8, 6), sharex=True, gridspec_kw={'height_ratios': [1, 3]})

# Plot output spikes
spikes = df[df['spike_out'] == 1]['n']
ax1.eventplot(spikes, color='black', linelengths=0.8)
ax1.set_ylabel('Spike\nOutput', fontsize=12)
ax1.set_yticks([])
ax1.set_xlim(df['n'].min(), df['n'].max())
ax1.set_title('Membrane Potential and Output Spikes (Figure 2 Style)', fontsize=14)

# Clean up top panel
ax1.spines['top'].set_visible(False)
ax1.spines['right'].set_visible(False)
ax1.spines['bottom'].set_visible(False)
ax1.tick_params(bottom=False)

# Plot membrane potential
ax2.plot(df['n'], df['V'], marker='o', linestyle='-', color='blue')

# Add vertical dashed lines from the peaks when spikes happen
for s in spikes:
    ax2.axvline(x=s, color='red', linestyle='--', alpha=0.6)

ax2.set_xlabel('Time Step (n)', fontsize=12)
ax2.set_ylabel('Membrane Potential (V)', fontsize=12)
ax2.grid(True, linestyle='--', alpha=0.6)
ax2.spines['top'].set_visible(False)
ax2.spines['right'].set_visible(False)

plt.tight_layout()
plt.savefig('figure2_style_plot.png', dpi=300)
plt.show()