export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="pt-BR">
      <body style={{ fontFamily: "system-ui, Arial", margin: 0, background: "#f6f7fb" }}>
        <div style={{ padding: 16, background: "#02449B", color: "white", fontWeight: 700 }}>
          ERP AGTEC • CAPSFARMA (Starter)
        </div>
        <div style={{ padding: 16 }}>{children}</div>
      </body>
    </html>
  );
}
