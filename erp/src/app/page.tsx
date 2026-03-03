async function getHealth() {
  const base = process.env.NEXT_PUBLIC_API_BASE || "http://localhost:3000";
  const r = await fetch(`${base}/health`, { cache: "no-store" });
  return r.json();
}

export default async function Page() {
  const health = await getHealth();

  return (
    <div style={{ background: "white", padding: 16, borderRadius: 10 }}>
      <h1 style={{ marginTop: 0 }}>ERP AGTEC rodando ✅</h1>
      <p>API Health:</p>
      <pre style={{ background: "#f2f3f5", padding: 12, borderRadius: 8 }}>
        {JSON.stringify(health, null, 2)}
      </pre>
      <p style={{ color: "#555" }}>
        Próximo passo: login + cadastros (Clientes, Itens, BOM, Estoque, OV/OF).
      </p>
    </div>
  );
}
