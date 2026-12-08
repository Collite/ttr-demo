// Executes the emitted winback SQL against a small, independent DuckDB fixture.
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.DriverManager;
import java.time.LocalDateTime;
import java.util.Map;
import java.util.Set;
import java.util.TreeSet;
import org.tatrman.ttrp.conform.JdbcStatements;

class WinbackSqlProbe {
    public static void main(String[] args) throws Exception {
        var asOf = LocalDateTime.parse("2026-11-02T00:00:00");
        var bindings = Map.<String, Object>of(
            "as_of", asOf, "quiet_months", 12, "active_orders", 4,
            "as_of_minus_quiet_months_months", asOf.minusMonths(12),
            "as_of_minus_quiet_months_months_minus_12_months", asOf.minusMonths(24),
            "as_of_minus_mail_window_days", asOf.minusDays(92));
        try (var db = DriverManager.getConnection("jdbc:duckdb:")) {
            var s = db.createStatement();
            s.execute("CREATE TABLE income_band(sk INT, lower_bound INT)");
            s.execute("INSERT INTO income_band VALUES (1,0),(2,100),(3,200),(4,300)");
            s.execute("CREATE TABLE household_demographics(sk INT, income_band INT)");
            s.execute("INSERT INTO household_demographics VALUES (11,1),(12,3),(13,4),(14,4),(15,4)"
                    + ",(16,4),(17,4),(18,4),(19,4),(20,4)");
            s.execute("CREATE TABLE customer(sk INT, hdemo INT, email TEXT)");
            s.execute("INSERT INTO customer SELECT sk, 10 + sk, 'customer-' || sk || '@customers.hartland.example' FROM range(1, 11) r(sk)");
            s.execute("CREATE TABLE \"order\"(order_number INT, customer INT, placed_date TIMESTAMP)");
            s.execute("INSERT INTO \"order\" SELECT c*10+i,c,TIMESTAMP '2025-06-01' FROM range(1,11) c(c),range(1,5) i(i)");
            s.execute("INSERT INTO \"order\" VALUES (100,5,TIMESTAMP '2026-10-01')");
            s.execute("CREATE TABLE winback_mail(customer INT, mailed_at TIMESTAMP, quarter TEXT, offer TEXT, run TEXT)");
            s.execute("INSERT INTO winback_mail VALUES (4,TIMESTAMP '2026-10-01','2026Q4','premium','old-run')");
            var lowerEdge = asOf.minusDays(92);
            try (var insert = db.prepareStatement(
                    "INSERT INTO winback_mail VALUES (?,?,'2026Q4','premium','boundary-run')")) {
                var boundaryMails = Map.of(
                    6, lowerEdge,
                    7, lowerEdge.minusSeconds(1),
                    8, asOf.minusSeconds(1),
                    9, asOf,
                    10, asOf.plusSeconds(1));
                for (var mail : boundaryMails.entrySet()) {
                    insert.setInt(1, mail.getKey());
                    insert.setObject(2, mail.getValue());
                    insert.addBatch();
                }
                insert.executeBatch();
            }
            for (var route : new String[]{"premium", "standard"}) {
                var sql = Files.readString(Path.of(args[0], "islands/offer." + route + ".sql"));
                var positional = JdbcStatements.INSTANCE.positional(sql);
                try (var ps = db.prepareStatement(positional.getFirst())) {
                    int i = 1;
                    for (var name : positional.getSecond()) ps.setObject(i++, bindings.get(name));
                    var actual = new TreeSet<Integer>();
                    try (var rows = ps.executeQuery()) {
                        while (rows.next()) {
                            int sk = rows.getInt("sk");
                            actual.add(sk);
                            // The route rows carry the mail action's address column (`emit { to: email }`).
                            var email = rows.getString("email");
                            if (!("customer-" + sk + "@customers.hartland.example").equals(email)) {
                                throw new AssertionError(route + ": customer " + sk + " has address " + email);
                            }
                        }
                    }
                    // Keys 7 and 10 had mail outside the inclusive historical window.
                    var expected = route.equals("premium") ? Set.of(2, 3, 7, 10) : Set.of(1);
                    if (!actual.equals(expected)) throw new AssertionError(route + ": " + actual + " != " + expected);
                    System.out.println(route + "=" + actual);
                }
            }
        }
    }
}
