import os
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np
from test_hier import parse_vcd_hierarchy

def plot_digital_bus(ax, t_steps, y_center, height=0.7, color='#1f77b4', text_color='black', fontsize=9):
    """
    Plots a multi-bit bus waveform with hexagonal/trapezoidal transitions and centered text.
    t_steps: list of (t_start, t_end, val_str)
    """
    for t0, t1, val in t_steps:
        if t1 <= t0:
            continue
        dt = min(0.3, (t1 - t0) * 0.15)
        # Polygon for bus segment
        top = y_center + height/2.0
        bot = y_center - height/2.0
        
        xs = [t0, t0 + dt, t1 - dt, t1, t1 - dt, t0 + dt, t0]
        ys = [y_center, top, top, y_center, bot, bot, y_center]
        ax.fill(xs, ys, color='#e8f0fe', alpha=0.9, zorder=2)
        ax.plot(xs, ys, color=color, lw=1.5, zorder=3)
        
        # Text label
        mid_x = (t0 + t1) / 2.0
        ax.text(mid_x, y_center, val, ha='center', va='center', fontsize=fontsize,
                fontweight='bold', color=text_color, zorder=4)

def plot_digital_bit(ax, t_events, t_range, y_low, y_high, color='#2ca02c', lw=1.8):
    """
    Plots a 1-bit digital signal trace.
    t_events: sorted list of (t, val)
    """
    t_start, t_end = t_range
    xs = [t_start]
    # initial value
    val = 0
    for t, v in t_events:
        if t <= t_start:
            try:
                val = int(v)
            except:
                val = 0
    ys = [y_low if val == 0 else y_high]
    
    cur_val = val
    for t, v in t_events:
        if t <= t_start:
            continue
        if t > t_end:
            break
        try:
            new_val = int(v)
        except:
            continue
        if new_val != cur_val:
            xs.extend([t, t])
            ys.extend([y_low if cur_val == 0 else y_high, y_low if new_val == 0 else y_high])
            cur_val = new_val
    xs.append(t_end)
    ys.append(y_low if cur_val == 0 else y_high)
    
    ax.plot(xs, ys, color=color, lw=lw, drawstyle='default', zorder=3)
    ax.fill_between(xs, y_low, ys, color=color, alpha=0.1, zorder=2)

print("Preparing Waveform (a): cla4_reg critical vector...")
# tb_cla4 VCD
vcd4_path = '/mnt/c/Users/pavan/Documents/Sem 3/VLSI/Project/part3/sim/tb_cla4.vcd'
d4 = parse_vcd_hierarchy(vcd4_path)

# Times in ns for critical vector:
# At 10250 ns, a=1111, b=0000, cin=0 applied.
# 10255 ns: posedge clk (input capture 1)
# 10265 ns: posedge clk (result capture 1: sum=1111, cout=0)
# 10270 ns: cin 0 -> 1 applied
# 10275 ns: posedge clk (input capture 2)
# 10285 ns: posedge clk (result capture 2: sum=0000, cout=1)
# 10286 ns: $finish

t_min_ns = 10245.0
t_max_ns = 10288.0

# Extract events scaled to ns
def get_sig_events(full_name, t_min, t_max):
    events = []
    for t_ps, v in d4.get(full_name, []):
        t_ns = t_ps / 1000.0
        events.append((t_ns, v))
    return events

clk_ev = get_sig_events('tb_cla4.clk', t_min_ns, t_max_ns)
cin_ev = get_sig_events('tb_cla4.cin', t_min_ns, t_max_ns)
cout_r_ev = get_sig_events('tb_cla4.cout_r', t_min_ns, t_max_ns)

# Create Plot (a)
fig, ax = plt.subplots(figsize=(12, 7), dpi=300)

signals_layout = [
    ('clk', 'bit', 6.0),
    ('a [3:0]', 'bus', 5.0),
    ('b [3:0]', 'bus', 4.0),
    ('cin', 'bit', 3.0),
    ('sum_r [3:0]', 'bus', 2.0),
    ('cout_r', 'bit', 1.0),
]

ax.set_ylim(0.2, 7.2)
ax.set_xlim(t_min_ns, t_max_ns)
ax.set_yticks([y for _, _, y in signals_layout])
ax.set_yticklabels([name for name, _, _ in signals_layout], fontsize=11, fontweight='bold')
ax.set_xlabel('Simulation Time (ns)', fontsize=11, fontweight='bold')
ax.set_title('Chinta Pavanesh-2025102080-Q3-PartIII-fig_cla4_critical\n4-bit Registered CLA (cla4_reg) Critical Path Vector (A=4\'b1111, B=4\'b0000, Cin 0->1)',
             fontsize=12, fontweight='bold', pad=15)

# Grid
ax.grid(True, which='both', axis='x', linestyle=':', color='gray', alpha=0.5)

# Plot clk
plot_digital_bit(ax, clk_ev, (t_min_ns, t_max_ns), 6.0 - 0.35, 6.0 + 0.35, color='#004080', lw=2.0)

# Plot a [3:0] -> constant 4'hF (1111)
plot_digital_bus(ax, [(t_min_ns, t_max_ns, "4'hF (1111)")], 5.0, height=0.6, color='#0066cc')

# Plot b [3:0] -> transitions to 4'h0 at 10250 ns
plot_digital_bus(ax, [(t_min_ns, 10250.0, "prev"), (10250.0, t_max_ns, "4'h0 (0000)")], 4.0, height=0.6, color='#0066cc')

# Plot cin
plot_digital_bit(ax, cin_ev, (t_min_ns, t_max_ns), 3.0 - 0.35, 3.0 + 0.35, color='#d95f02', lw=2.0)

# Plot sum_r [3:0]
plot_digital_bus(ax, [
    (t_min_ns, 10265.0, "prev"),
    (10265.0, 10285.0, "4'hF (1111)"),
    (10285.0, t_max_ns, "4'h0 (0000)")
], 2.0, height=0.6, color='#7570b3')

# Plot cout_r
plot_digital_bit(ax, cout_r_ev, (t_min_ns, t_max_ns), 1.0 - 0.35, 1.0 + 0.35, color='#e7298a', lw=2.0)

# Vertical clock edge markers and annotations
edges = [
    (10255.0, 'Edge 1 (10255 ns)\nInput Capture\nCin=0 captured', 'top'),
    (10265.0, 'Edge 2 (10265 ns)\nResult Capture 1\nSum=1111, Cout=0', 'bottom'),
    (10275.0, 'Edge 3 (10275 ns)\nInput Capture\nCin=1 captured', 'top'),
    (10285.0, 'Edge 4 (10285 ns)\nResult Capture 2\nSum=0000, Cout=1', 'bottom'),
]

for t_e, label, pos in edges:
    ax.axvline(t_e, color='red', linestyle='--', lw=1.5, alpha=0.8, zorder=5)
    y_pos = 6.7 if pos == 'top' else 0.45
    va_pos = 'top' if pos == 'top' else 'bottom'
    ax.text(t_e, y_pos, label, ha='center', va=va_pos, fontsize=8.5, fontweight='bold',
            bbox=dict(boxstyle='round,pad=0.2', facecolor='#ffffcc', edgecolor='red', alpha=0.9), zorder=6)

# Annotate 2-clock latency explanation
ax.annotate('Cin applied = 0\n(at negedge 10250 ns)', xy=(10250.0, 3.0), xytext=(10247.0, 3.6),
            arrowprops=dict(facecolor='black', arrowstyle='->', lw=1.2), fontsize=8, fontweight='bold')

ax.annotate('Cin toggles 0 -> 1\n(Critical carry propagation trigger)', xy=(10270.0, 3.2), xytext=(10262.0, 3.6),
            arrowprops=dict(facecolor='red', arrowstyle='->', lw=1.2), fontsize=8.5, fontweight='bold', color='darkred')

ax.text(10266.0, 2.5, 'Expected: A(1111) + B(0000) + Cin(0) = 0_1111\nResult appears 2 cycles after apply',
        fontsize=8.5, color='#333333', style='italic')

ax.text(10278.0, 1.5, 'Expected: A(1111) + B(0000) + Cin(1) = 1_0000\nFull look-ahead carry ripples C1->C2->C3->C4',
        fontsize=8.5, color='#990000', fontweight='bold')

plt.tight_layout()
fig_a_path = '/mnt/c/Users/pavan/Documents/Sem 3/VLSI/Project/part3/sim/cla4_critical_wave.png'
plt.savefig(fig_a_path, dpi=300)
plt.close()
print(f"Saved {fig_a_path}")

print("Preparing Waveform (b): cla8_simd mode 0 vs mode 1...")
# tb_cla8_wave VCD
vcd8_path = '/mnt/c/Users/pavan/Documents/Sem 3/VLSI/Project/part3/sim/tb_cla8_wave.vcd'
d8 = parse_vcd_hierarchy(vcd8_path)

# Time range for directed vectors in Test 2:
# In sample_vcd8:
# 20 ns to 135 ns covers:
# Vector 1: A=FF, B=00, Cin=0, mode=0 (result at 25 ns)
# Vector 2: A=FF, B=00, Cin=1, mode=0 (apply at 30 ns, input cap at 35 ns, result at 45 ns)
# Vector 3: A=FF, B=00, Cin=0, mode=1 (result at 65 ns)
# Vector 4: A=FF, B=00, Cin=1, mode=1 (apply at 70 ns, input cap at 75 ns, result at 85 ns)
# Vector 5: A=0F, B=01, Cin=0, mode=0 (apply at 90 ns, input cap at 95 ns, result at 105 ns)
# Vector 6: A=0F, B=01, Cin=0, mode=1 (apply at 110 ns, input cap at 115 ns, result at 125 ns)

# Let's map ps time to relative ns from 262140000 ps:
# t_rel = (t_ps - 262140000) / 1000.0
t8_min_ns = 25.0
t8_max_ns = 135.0

def get_sig8_events(full_name):
    events = []
    for t_ps, v in d8.get(full_name, []):
        t_ns = (t_ps - 262140000) / 1000.0
        events.append((t_ns, v))
    return events

clk8_ev = get_sig8_events('tb_cla8.clk')
cin8_ev = get_sig8_events('tb_cla8.cin')
mode8_ev = get_sig8_events('tb_cla8.mode')
c0_ev = get_sig8_events('tb_cla8.rc0_simd')
c1_ev = get_sig8_events('tb_cla8.rc1_simd')

# Multi-bit bus events for a, b, rs_simd
def format_hex(b_str, bits=8):
    try:
        val = int(b_str, 2)
        hex_digits = (bits + 3) // 4
        return f"{bits}'h{val:0{hex_digits}X}"
    except:
        return b_str

# Bus segments for a:
a_segments = [
    (25.0, 90.0, "8'hFF"),
    (90.0, 130.0, "8'h0F"),
    (130.0, 135.0, "8'hFF")
]

# Bus segments for b:
b_segments = [
    (25.0, 90.0, "8'h00"),
    (90.0, 130.0, "8'h01"),
    (130.0, 135.0, "8'hFF")
]

# Bus segments for rs_simd:
# From sample_vcd8:
# at 25 ns: 11111111 (8'hFF)
# at 45 ns: 0 (8'h00)
# at 65 ns: 11111111 (8'hFF)
# at 85 ns: 11110000 (8'hF0)
# at 105 ns: 10000 (8'h10)
# at 125 ns: 0 (8'h00)
sum8_segments = [
    (25.0, 45.0, "8'hFF"),
    (45.0, 65.0, "8'h00"),
    (65.0, 85.0, "8'hFF"),
    (85.0, 105.0, "8'hF0"),
    (105.0, 125.0, "8'h10"),
    (125.0, 135.0, "8'h00"),
]

fig, ax = plt.subplots(figsize=(15, 8.5), dpi=300)

signals8_layout = [
    ('clk', 'bit', 8.0),
    ('simd_mode', 'bit', 7.0),
    ('a [7:0]', 'bus', 6.0),
    ('b [7:0]', 'bus', 5.0),
    ('cin', 'bit', 4.0),
    ('sum [7:0]', 'bus', 3.0),
    ('cout0', 'bit', 2.0),
    ('cout1', 'bit', 1.0),
]

ax.set_ylim(0.2, 9.2)
ax.set_xlim(t8_min_ns, t8_max_ns)
ax.set_yticks([y for _, _, y in signals8_layout])
ax.set_yticklabels([name for name, _, _ in signals8_layout], fontsize=11, fontweight='bold')
ax.set_xlabel('Relative Simulation Time (ns)', fontsize=11, fontweight='bold')
ax.set_title('Chinta Pavanesh-2025102080-Q3-PartIII-fig_cla8_simd_modes\n8-bit SIMD Adder (cla8_simd): Mode 0 (8-bit CLA) vs Mode 1 (Dual 4-bit CLA)',
             fontsize=13, fontweight='bold', pad=15)

ax.grid(True, which='both', axis='x', linestyle=':', color='gray', alpha=0.5)

# Plot signals
plot_digital_bit(ax, clk8_ev, (t8_min_ns, t8_max_ns), 8.0 - 0.35, 8.0 + 0.35, color='#004080', lw=2.0)
plot_digital_bit(ax, mode8_ev, (t8_min_ns, t8_max_ns), 7.0 - 0.35, 7.0 + 0.35, color='#7570b3', lw=2.0)
plot_digital_bus(ax, a_segments, 6.0, height=0.6, color='#0066cc')
plot_digital_bus(ax, b_segments, 5.0, height=0.6, color='#0066cc')
plot_digital_bit(ax, cin8_ev, (t8_min_ns, t8_max_ns), 4.0 - 0.35, 4.0 + 0.35, color='#d95f02', lw=2.0)
plot_digital_bus(ax, sum8_segments, 3.0, height=0.6, color='#1b9e77')
plot_digital_bit(ax, c0_ev, (t8_min_ns, t8_max_ns), 2.0 - 0.35, 2.0 + 0.35, color='#e6ab02', lw=2.0)
plot_digital_bit(ax, c1_ev, (t8_min_ns, t8_max_ns), 1.0 - 0.35, 1.0 + 0.35, color='#e7298a', lw=2.0)

# Shade each of the 4 vectors of interest
# Vector A: A=FF, B=00, Cin=1, Mode=0 -> captured at 45 ns
# Vector B: A=FF, B=00, Cin=1, Mode=1 -> captured at 85 ns
# Vector C: A=0F, B=01, Cin=0, Mode=0 -> captured at 105 ns
# Vector D: A=0F, B=01, Cin=0, Mode=1 -> captured at 125 ns

vectors_info = [
    (30.0, 45.0, 65.0, "VECTOR 1: Mode 0 (8-bit)\nA=FF, B=00, Cin=1\nSum=8'h00, Cout0=1, Cout1=1\nCarry CROSSES nibble boundary!", '#e8f4f8', 0.45),
    (70.0, 85.0, 105.0, "VECTOR 2: Mode 1 (Dual 4-bit)\nA=FF, B=00, Cin=1\nSum=8'hF0, Cout0=1, Cout1=0\nCarry BLOCKED at boundary!", '#fff2e6', 0.45),
    (90.0, 105.0, 125.0, "VECTOR 3: Mode 0 (8-bit)\nA=0F, B=01, Cin=0\nSum=8'h10, Cout0=1, Cout1=0\nCarry CROSSES to high nibble!", '#e8f8e8', 0.45),
    (110.0, 125.0, 135.0, "VECTOR 4: Mode 1 (Dual 4-bit)\nA=0F, B=01, Cin=0\nSum=8'h00, Cout0=1, Cout1=0\nCarry BLOCKED, high nibble=0!", '#fbf0f8', 1.45),
]

for apply_t, cap_t, next_t, desc, bg_color, y_box in vectors_info:
    ax.axvspan(cap_t, next_t, color=bg_color, alpha=0.45, zorder=1)
    ax.axvline(cap_t, color='red', linestyle='--', lw=1.2, zorder=5)
    ax.text(cap_t + 0.5, 8.7, f"Result Capture\nt={cap_t} ns", fontsize=8, fontweight='bold', color='darkred', zorder=6)
    ax.text(cap_t + (next_t - cap_t)/2.0, y_box, desc, ha='center', va='bottom', fontsize=7.5, fontweight='bold',
            bbox=dict(boxstyle='round,pad=0.25', facecolor=bg_color, edgecolor='gray', alpha=0.9), zorder=6)

plt.tight_layout()
fig_b_path = '/mnt/c/Users/pavan/Documents/Sem 3/VLSI/Project/part3/sim/cla8_simd_modes_wave.png'
plt.savefig(fig_b_path, dpi=300)
plt.close()
print(f"Saved {fig_b_path}")
print("Waveform generation complete!")
