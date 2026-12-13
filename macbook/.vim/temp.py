import numpy as np
import matplotlib.pyplot as plt
from mpl_interactions import zoom_factory

plt.rcParams.update({
    "text.usetex": True,
    "font.family": ["Computer Modern Roman"],
    "savefig.dpi": 500,
    "savefig.bbox": "tight",
    "font.size": 20,
    "lines.markersize": 10,
})

n = 2026
a = [0 for i in range(n+1)]
a[1] = 1
for i in range(2,n+1,1):
    a[i] = np.sin(a[i-1])

fig, ax = plt.subplots(figsize=(8,8))
ax.plot(list(range(1,n+1,1)), a[1:], '.')
ax.set_xlabel(r"Index, $n$")
ax.set_ylabel(r"$a_n=\sin(a_{n-1})$")
plt.savefig("plot.png")
disconnect_zoom = zoom_factory(ax)
plt.show()
