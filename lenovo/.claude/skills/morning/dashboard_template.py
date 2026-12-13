"""Scaffold for the per-figure scripts /morning writes into show/.

Substitutions: {n} {slug} {ensemble} {ens_path} {caption} {source} {env_lines}
{loader} {body}

The result must be SELF-CONTAINED and must produce exactly one PNG.  It does not
import the project plotter and does not put the project on sys.path: a script in
show/ has to keep drawing the same figure after the plotter moves on, so
whatever it needs is copied in and frozen.  {source}, when the figure derives
from an existing plotter, names the file the code came from -- provenance, not a
dependency.

{loader} reads the data this one figure needs; {body} draws it into `fig`.  Both
are written by the agent for the figure at hand.  Keep the rcParams block
verbatim: it is the project's plotting style, and figures drawn without it do not
match the rest of show/.

Comment style, in the TEMPLATE below and in every {loader}/{body} written into
it: exactly one space after the "#", comments state why (invariants, units,
index conventions, departures from the source plotter) and never restate the
next line, no section-divider banners, no commented-out dead code except the
trailing plt.show().  At most 10% of the emitted script's physical lines may
carry a comment.
"""

TEMPLATE = '''# Regenerates {n}a-{ensemble}-{slug}.png from the archived ensemble, and nothing
# else.  Self-contained by design: no import of the project plotter, so this
# script keeps drawing the same figure after that plotter changes.
#
# {caption}
#
# Panel code copied from {source} on {today}; units SI unless a name says otherwise.
import json
import glob
import os

import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ens = "{ens_path}"
here = os.path.dirname(os.path.abspath(__file__))
png = os.path.join(here, "{n}a-{ensemble}-{slug}.png")
{env_lines}

{loader}

plt.rcParams.update({{
    "text.usetex": True,
    "font.family": ["Computer Modern Roman"],
    "savefig.dpi": 500,
    "savefig.bbox": "tight",
    "font.size": 20,
    "lines.markersize": 10,
}})

{body}

# PNG size ~ dpi^2, so a breach of the 500 kB cap is corrected by
# sqrt(target/actual); the 0.95 keeps the retry off the cap and 60 dpi is the
# floor below which the 2x text stops being legible.
fig.savefig(png)
dpi = plt.rcParams["savefig.dpi"]
while os.path.getsize(png) > 500e3 and dpi > 60:
    dpi = max(60, dpi*np.sqrt(500e3/os.path.getsize(png))*0.95)
    fig.savefig(png, dpi=dpi)
print(png, "(%.0f kB @ %.0f dpi)" % (os.path.getsize(png)/1e3, dpi))
# plt.show()
'''
