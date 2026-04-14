export default function Home() {
  const env = process.env.NEXT_PUBLIC_APP_ENV ?? "local";

  return (
    <main className="min-h-screen bg-gray-950 flex flex-col items-center justify-center gap-6 px-4">
      <h1 className="text-6xl font-bold text-white tracking-tight">
        Hello, World
      </h1>
      <p className="text-xl text-gray-400">
        Deployed to Vercel with Terraform
      </p>
      <p className="text-sm text-gray-600">Anthon Hassel</p>
      <span className="mt-2 inline-block rounded-full bg-emerald-900/60 px-3 py-1 text-xs font-medium text-emerald-300 ring-1 ring-emerald-700">
        {env}
      </span>
    </main>
  );
}
