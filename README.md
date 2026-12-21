# Transform the reports to PDF

```
nix run git+https://github.com/rezarajan/nix-md2pdf -- Rapport.md
nix run git+https://github.com/rezarajan/nix-md2pdf -- Rapport-NB.md
```

# Run the notebooks with an R kernel

With Nix installed, start the project shell and launch JupyterLab:

```
nix develop
jupyter lab TP2-NB.ipynb
```

The flake provides R with the `IRkernel` and `e1071` packages, plus JupyterLab
and Notebook. The R kernel is registered for Jupyter automatically.
