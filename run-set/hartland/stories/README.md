# Hartland · Nine presenter kits

Start at [index.html](index.html). Unzip before opening and keep the folders together for the relative links. The audience page and presenter page are printable HTML. A notebook can be copied on its own and run without a database. Only the optional links back to the guide depend on the directory layout.

## Run one notebook

From this directory, in a Python 3.11–3.13 environment, install the packages once. Skip installation if the current Jupyter kernel already has pandas and Matplotlib.

    python3 -m venv .venv
    .venv/bin/python -m pip install -r requirements.txt
    .venv/bin/jupyter lab --no-browser

Open the local address printed by Jupyter, choose a story folder and open the .ipynb in a Python 3 kernel. Use **Run All Cells**. The expandable data cell holds the frozen query output. The tables and plots are calculated locally. Experiment in section 4. Restart and run all to restore the baseline. Aggregate results cannot reconstruct earlier joins, individual events or new time windows outside the result.

## Use the SQL script

Use only a fresh connection to a trusted, isolated copy of the matching pilot with its five observation views. The pack contains no login details, database dump or role grants. The SQL needs permission to read the referenced pilot objects. It does not use or open shared cluster access. Use [the SQL guide](../README-SQL.md) for prerequisites.

For example, from this directory, with your approved local pilot connection selected in the environment, run

    psql -X -v ON_ERROR_STOP=1 -f 01-chrudim/chrudim.sql

Or run the entire script in a new SQL console, including the final rollback. If a client halts on error, close the session or roll it back. The script sets a local search path and timeouts. Check the headline totals in the comments against the output before presenting. Verify the input version, date boundaries and join grain if they differ. Do not mix in the history world.

## Reading an approved result view

The full scripts exercise source joins. On an isolated copy restricted to the reviewed result views, ask for the corresponding output instead. For example, the following returns the existing stock scene in day order.

    BEGIN READ ONLY;
    SELECT * FROM nh_story_output.stock ORDER BY day;
    ROLLBACK;

The other eight view names match the script stems. This option only applies where an operator has enabled the reviewed views and granted the appropriate scope. No shared access is included here.

## Provenance

The D214 synthetic Czech pilot covers 1 January 2024 through 31 December 2025. The notebooks embed the D216 PostgreSQL 16 results of 27 December 2026. The read-only scripts add comments and a transaction wrapper to the [scene queries](../sql). The 877 earlier comparisons were against the offline rehearsal. They do not prove model translation, reader privileges or current live results. The named Studio pilot and the offline rehearsal are separate delivery paths.

See [source licence](../LICENSE) and [data notice](../NOTICE.md). © OpenStreetMap contributors. Zdroj: ČSÚ.
