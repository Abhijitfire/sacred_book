'use client';

import React, { useEffect, useState } from 'react';
import { apiFetch } from '@/lib/api';

interface PassageItem {
  id: string;
  canonical_ref: string;
  passage_type: string;
  original_text: string;
  transliteration?: string | null;
  translation?: string | null;
  raag_name?: string | null;
  mahalla?: string | null;
}

export function ScripturesManager({
  mode,
}: {
  mode: 'scriptures' | 'gita' | 'gurbani';
}) {
  const [tab, setTab] = useState<'gita' | 'gurbani'>(
    mode === 'gurbani' ? 'gurbani' : 'gita'
  );
  const [adhyaya, setAdhyaya] = useState(2);
  const [ang, setAng] = useState(1);
  const [passages, setPassages] = useState<PassageItem[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (mode === 'gita') setTab('gita');
    if (mode === 'gurbani') setTab('gurbani');
  }, [mode]);

  useEffect(() => {
    setLoading(true);
    setError(null);
    const path =
      tab === 'gita'
        ? `/scriptures/gita/chapters/${adhyaya}/shlokas`
        : `/scriptures/gurbani/angs/${ang}`;

    apiFetch<PassageItem[]>(path)
      .then((data) => {
        setPassages(data);
        setLoading(false);
      })
      .catch((err: Error) => {
        setError(err.message);
        setPassages([]);
        setLoading(false);
      });
  }, [tab, adhyaya, ang]);

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div className="flex items-center gap-2">
          <button
            onClick={() => setTab('gita')}
            className={`px-4 py-2 rounded-lg text-sm font-medium ${
              tab === 'gita'
                ? 'bg-forest text-white'
                : 'bg-white border border-stone-200 text-stone-700'
            }`}
          >
            Bhagavad Gita (Adhyaya / Shloka)
          </button>
          <button
            onClick={() => setTab('gurbani')}
            className={`px-4 py-2 rounded-lg text-sm font-medium ${
              tab === 'gurbani'
                ? 'bg-forest text-white'
                : 'bg-white border border-stone-200 text-stone-700'
            }`}
          >
            Sri Guru Granth Sahib Ji (Ang / Shabad)
          </button>
        </div>

        {tab === 'gita' ? (
          <div className="flex items-center gap-2 text-sm">
            <label className="text-stone-600">Adhyaya:</label>
            <select
              value={adhyaya}
              onChange={(e) => setAdhyaya(Number(e.target.value))}
              className="border border-stone-200 rounded-lg px-3 py-1.5 bg-white"
            >
              {Array.from({ length: 18 }, (_, i) => i + 1).map((n) => (
                <option key={n} value={n}>
                  Adhyaya {n}
                </option>
              ))}
            </select>
          </div>
        ) : (
          <div className="flex items-center gap-2 text-sm">
            <label className="text-stone-600">Ang (1–1430):</label>
            <input
              type="number"
              min={1}
              max={1430}
              value={ang}
              onChange={(e) =>
                setAng(Math.max(1, Math.min(1430, Number(e.target.value) || 1)))
              }
              className="border border-stone-200 rounded-lg px-3 py-1.5 bg-white w-24"
            />
          </div>
        )}
      </div>

      {error && (
        <div className="p-4 rounded-xl bg-amber-50 border border-amber-200 text-amber-900 text-sm">
          Unable to load passages from backend ({error}). Ensure PostgreSQL is connected.
        </div>
      )}

      {loading ? (
        <div className="p-8 text-center text-sm text-stone-500">
          Loading passages...
        </div>
      ) : passages.length === 0 ? (
        <div className="bg-white rounded-xl border border-stone-200 p-8 text-center text-sm text-stone-500">
          No passages found in database for this selection.
        </div>
      ) : (
        <div className="bg-white rounded-xl border border-stone-200 overflow-hidden">
          <table className="w-full text-left text-sm">
            <thead className="bg-stone-50 border-b border-stone-200 text-stone-600">
              <tr>
                <th className="px-4 py-3 font-medium">Reference</th>
                <th className="px-4 py-3 font-medium">Original Text</th>
                <th className="px-4 py-3 font-medium">Translation</th>
                <th className="px-4 py-3 font-medium">Status</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-stone-100">
              {passages.map((p) => (
                <tr key={p.id} className="hover:bg-stone-50/60">
                  <td className="px-4 py-3 font-medium text-forest whitespace-nowrap">
                    {p.canonical_ref}
                  </td>
                  <td className="px-4 py-3 max-w-xs truncate">{p.original_text}</td>
                  <td className="px-4 py-3 max-w-sm truncate text-stone-600">
                    {p.translation || '—'}
                  </td>
                  <td className="px-4 py-3">
                    <span className="text-xs px-2 py-0.5 rounded-full bg-emerald-50 text-emerald-700 font-medium">
                      Verified
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}
