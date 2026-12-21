import { after, beforeEach, describe, test } from 'node:test';
import assert from 'node:assert/strict';
import { assertSucceeds } from '@firebase/rules-unit-testing';
import { Timestamp } from 'firebase-admin/firestore';
import { doc, serverTimestamp, updateDoc } from 'firebase/firestore';
import { TITLE_COLLECTIONS, renewExpiredCopies } from '../../cleanup/expired-copies.js';
import { collectionsInApp } from '../user-collections.js';
import {
  MissingTitleError,
  TitleNotFoundError,
  RateLimitedError,
  TmdbError,
  UnauthorizedError,
} from '../../cleanup/tmdb-copy.js';
import { clearEmulators, createAccount, createAdmin, movieIds } from './admin-environment.js';
import { createTestEnvironment, googleContext } from '../environment.js';

// Cópias do TMDB com mais de 180 dias (decisões 013 e 017): a limpeza
// mensal renova pelo TMDB as que a Estante não renovou. O NOW longe da hora
// real separa o relógio de quem roda do relógio do servidor.
const DAY = 24 * 60 * 60 * 1000;
const NOW = new Date('2040-01-01T12:00:00Z');
const EMPTY = { expired: 0, renewed: 0, removed: 0, failed: 0, noTitle: 0, skipped: 0, stopped: null };
const NOT_FOUND = () => new TitleNotFoundError('sumiu');
const POSTER = '/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg';
const NEW_POSTER = '/novoPoster123.jpg';

function daysAgo(days) {
  return Timestamp.fromDate(new Date(NOW.getTime() - days * DAY));
}

// Responde cada filme com uma cópia ou um erro, e guarda o que foi pedido.
function fakeSource(answers = {}) {
  const requested = [];
  const requestedFrom = [];
  return {
    requested,
    requestedFrom,
    async fetchCopy(movieId, collection) {
      requested.push(movieId);
      requestedFrom.push(`${collection}/${movieId}`);
      const answer = answers[movieId] ?? { title: 'Título novo', posterPath: NEW_POSTER };
      if (answer instanceof Error) throw answer;
      return answer;
    },
  };
}

describe('cópias vencidas do TMDB', () => {
  // Fora as listas, que não têm cópia do TMDB, toda subcoleção entra na
  // limpeza: uma esquecida passaria do prazo de 6 meses.
  test('deve procurar as cópias em todas as subcoleções do app com título', () => {
    assert.deepEqual(
      [...TITLE_COLLECTIONS].sort(),
      collectionsInApp().filter((name) => name !== 'lists'),
    );
  });

  const admin = createAdmin();
  const { auth, db } = admin;

  beforeEach(async () => {
    await clearEmulators();
    await createAccount(auth, 'alice');
  });
  after(() => admin.close());

  function addMovie(movieId, { ageDays, ...fields } = {}) {
    return db.doc(`users/alice/movies/${movieId}`).set({
      title: 'Título antigo',
      posterPath: POSTER,
      cachedAt: daysAgo(ageDays ?? 200),
      watchedAt: daysAgo(300),
      ...fields,
    });
  }

  async function movie(movieId) {
    return (await db.doc(`users/alice/movies/${movieId}`).get()).data();
  }

  function renew(source, options = {}) {
    return renewExpiredCopies({ db, source, now: NOW, ...options });
  }

  test('deve renovar o título e o pôster da cópia vencida', async () => {
    await addMovie('550');

    await renew(fakeSource());

    const { title, posterPath } = await movie('550');
    assert.deepEqual({ title, posterPath }, { title: 'Título novo', posterPath: NEW_POSTER });
  });

  test('deve renovar o cachedAt com a hora do servidor', async () => {
    await addMovie('550');

    await renew(fakeSource());

    assert.ok(Math.abs((await movie('550')).cachedAt.toMillis() - Date.now()) < 60_000);
  });

  test('deve manter as marcas ao renovar a cópia', async () => {
    await addMovie('550', { favoriteAt: daysAgo(250) });

    await renew(fakeSource());

    const { watchedAt, favoriteAt } = await movie('550');
    assert.deepEqual(
      { watchedAt, favoriteAt },
      { watchedAt: daysAgo(300), favoriteAt: daysAgo(250) },
    );
  });

  // Decisão 018: a nota e o dia em que assistiu são do usuário, e não do
  // TMDB, e por isso a renovação não toca neles.
  test('deve manter a nota, o dia e o comentário ao renovar a cópia', async () => {
    await addMovie('550', { rating: 7, watchedOn: '2039-06-15', comment: 'Bom' });

    await renew(fakeSource());

    const { rating, watchedOn, comment } = await movie('550');
    assert.deepEqual(
      { rating, watchedOn, comment },
      { rating: 7, watchedOn: '2039-06-15', comment: 'Bom' },
    );
  });

  // Decisão 019: o filme pode estar só numa lista, sem marca nenhuma.
  function addListOnlyMovie(movieId) {
    return db.doc(`users/alice/movies/${movieId}`).set({
      title: 'Título antigo',
      cachedAt: daysAgo(200),
      lists: { Lst0aBcDeFgHiJkLmNoP: daysAgo(210) },
    });
  }

  test('deve renovar a cópia do filme só numa lista e manter a lista', async () => {
    await addListOnlyMovie('550');

    await renew(fakeSource());

    const { title, lists } = await movie('550');
    assert.deepEqual(
      { title, lists },
      { title: 'Título novo', lists: { Lst0aBcDeFgHiJkLmNoP: daysAgo(210) } },
    );
  });

  test('deve apagar o filme só numa lista que sumiu do TMDB', async () => {
    await addListOnlyMovie('550');

    await renew(fakeSource({ 550: NOT_FOUND() }));

    assert.deepEqual(await movieIds(db, 'alice'), []);
  });

  test('deve tirar o pôster quando o TMDB não manda um', async () => {
    await addMovie('550');

    await renew(fakeSource({ 550: { title: 'Título novo', posterPath: null } }));

    assert.equal('posterPath' in (await movie('550')), false);
  });

  test('não deve mexer na cópia dentro do prazo', async () => {
    await addMovie('550', { ageDays: 179 });
    const source = fakeSource();

    await renew(source);

    assert.deepEqual(source.requested, []);
  });

  test('deve tratar como vencida a cópia com exatamente 180 dias, como o app', async () => {
    await addMovie('550', { ageDays: 180 });
    const source = fakeSource();

    await renew(source);

    assert.deepEqual(source.requested, [550]);
  });

  test('deve apagar o filme que sumiu do TMDB', async () => {
    await addMovie('550');

    await renew(fakeSource({ 550: NOT_FOUND() }));

    assert.deepEqual(await movieIds(db, 'alice'), []);
  });

  test('deve seguir para o próximo filme quando um falha', async () => {
    await addMovie('550');
    await addMovie('603');

    await renew(fakeSource({ 550: new TmdbError('500') }));

    assert.equal((await movie('603')).title, 'Título novo');
  });

  test('deve contar as cópias renovadas, os filmes apagados, as falhas e os sem título', async () => {
    for (const id of ['13', '550', '603', '680', '807']) await addMovie(id);

    const report = await renew(fakeSource({
      603: NOT_FOUND(),
      680: new MissingTitleError('sem título'),
      807: new TmdbError('500'),
    }));

    assert.deepEqual(report, { ...EMPTY, expired: 5, renewed: 2, removed: 1, failed: 1, noTitle: 1 });
  });

  test('deve parar no limite de requisições do TMDB e deixar o resto vencido', async () => {
    await addMovie('13');
    await addMovie('550');
    const source = fakeSource({ 13: new RateLimitedError('429') });

    const report = await renew(source);

    assert.deepEqual(
      { requested: source.requested, report },
      { requested: [13], report: { ...EMPTY, expired: 2, stopped: 'rate-limit' } },
    );
  });

  test('na simulação, deve contar as vencidas sem chamar o TMDB nem gravar', async () => {
    await addMovie('550');
    const source = fakeSource();

    const report = await renew(source, { dryRun: true });

    assert.deepEqual(
      { report, requested: source.requested, title: (await movie('550')).title },
      {
        report: { ...EMPTY, expired: 1 },
        requested: [],
        title: 'Título antigo',
      },
    );
  });

  test('deve parar quando o TMDB recusa o token', async () => {
    await addMovie('13');
    await addMovie('550');
    const source = fakeSource({ 13: new UnauthorizedError('401') });

    const report = await renew(source);

    assert.deepEqual(
      { requested: source.requested, stopped: report.stopped },
      { requested: [13], stopped: 'unauthorized' },
    );
  });

  // Vários 404 seguidos sugerem um problema do lado do TMDB, e não filmes
  // removidos: a limpeza para sem apagar o quinto.
  test('deve parar no quinto 404 seguido sem apagar esse filme', async () => {
    const ids = ['1', '2', '3', '4', '5', '6'];
    for (const id of ids) await addMovie(id);
    const source = fakeSource(Object.fromEntries(ids.map((id) => [id, NOT_FOUND()])));

    const report = await renew(source);

    assert.deepEqual(
      { removed: report.removed, stopped: report.stopped, left: await movieIds(db, 'alice') },
      { removed: 4, stopped: 'not-found-streak', left: ['5', '6'] },
    );
  });

  test('deve recomeçar a contagem de 404 depois de uma cópia renovada', async () => {
    const ids = ['1', '2', '3', '4', '5', '6'];
    for (const id of ids) await addMovie(id);
    const answers = Object.fromEntries(ids.map((id) => [id, NOT_FOUND()]));
    delete answers['3'];

    const report = await renew(fakeSource(answers));

    assert.deepEqual({ removed: report.removed, stopped: report.stopped }, { removed: 5, stopped: null });
  });

  test('deve pular o filme desmarcado enquanto o TMDB respondia', async () => {
    await addMovie('13');
    await addMovie('550');
    const source = {
      async fetchCopy(movieId) {
        if (movieId === 13) await db.doc('users/alice/movies/13').delete();
        return { title: 'Título novo', posterPath: null };
      },
    };

    const report = await renew(source);

    assert.deepEqual({ renewed: report.renewed, skipped: report.skipped }, { renewed: 1, skipped: 1 });
  });

  test('deve parar quando a cota do Firestore acaba', async () => {
    await addMovie('13');
    await addMovie('550');
    const quota = Object.assign(new Error('RESOURCE_EXHAUSTED'), { code: 8 });

    const report = await renew(fakeSource({ 13: quota }));

    assert.equal(report.stopped, 'quota');
  });

  test('deve parar no teto de escritas da execução', async () => {
    await addMovie('13');
    await addMovie('550');

    const report = await renew(fakeSource(), { maxWrites: 1 });

    assert.deepEqual({ renewed: report.renewed, stopped: report.stopped }, { renewed: 1, stopped: 'write-limit' });
  });

  test('deve ignorar as contas da lista de puladas', async () => {
    await addMovie('550');

    const report = await renew(fakeSource(), { dryRun: true, skipUserIds: new Set(['alice']) });

    assert.equal(report.expired, 0);
  });

  test('deve levar no erro inesperado o que já tinha feito', async () => {
    await addMovie('13');
    await addMovie('550');

    await assert.rejects(
      renew(fakeSource({ 550: new TypeError('bug') })),
      (error) => error.partialReport?.renewed === 1,
    );
  });

  function addSeries(seriesId, fields = {}) {
    return db.doc(`users/alice/series/${seriesId}`).set({
      title: 'Título antigo',
      posterPath: POSTER,
      cachedAt: daysAgo(200),
      watchedAt: daysAgo(300),
      ...fields,
    });
  }

  async function series(seriesId) {
    return (await db.doc(`users/alice/series/${seriesId}`).get()).data();
  }

  test('deve renovar a cópia vencida da série', async () => {
    await addSeries('1396');

    await renew(fakeSource());

    const { title, posterPath } = await series('1396');
    assert.deepEqual({ title, posterPath }, { title: 'Título novo', posterPath: NEW_POSTER });
  });

  test('deve manter as marcas, a nota e o dia ao renovar a série', async () => {
    const kept = { favoriteAt: daysAgo(250), rating: 7, watchedOn: '2039-06-15' };
    await addSeries('1396', kept);

    await renew(fakeSource());

    const { title: _, posterPath: __, cachedAt: ___, ...rest } = await series('1396');
    assert.deepEqual(rest, { watchedAt: daysAgo(300), ...kept });
  });

  // O mesmo id pode ser um filme e uma série (decisão 026).
  test('deve buscar o filme e a série de mesmo id cada um no seu endereço', async () => {
    await addMovie('550');
    await addSeries('550');
    const source = fakeSource();

    await renew(source);

    assert.deepEqual(source.requestedFrom, ['movies/550', 'series/550']);
  });

  test('deve apagar a série que sumiu do TMDB e manter o filme de mesmo id', async () => {
    await addMovie('550', { ageDays: 10 });
    await addSeries('550');

    await renew(fakeSource({ 550: NOT_FOUND() }));

    assert.deepEqual(
      { movies: await movieIds(db, 'alice'), series: await series('550') },
      { movies: ['550'], series: undefined },
    );
  });

  test('deve somar filmes e séries no teto de escritas', async () => {
    await addMovie('13');
    await addSeries('1396');

    const report = await renew(fakeSource(), { maxWrites: 1 });

    assert.deepEqual(
      { expired: report.expired, renewed: report.renewed, stopped: report.stopped },
      { expired: 2, renewed: 1, stopped: 'write-limit' },
    );
  });

  // Com só o /tv com defeito, os filmes renovados entre as séries não podem
  // zerar a contagem delas: a perda de marcas, nota e dia não tem volta.
  test('deve parar nos 404 seguidos das séries mesmo com filmes renovados no meio', async () => {
    const answers = {};
    for (const [index, uid] of ['ana', 'bia', 'caio'].entries()) {
      const copy = { title: 'Título antigo', cachedAt: daysAgo(200), watchedAt: daysAgo(300) };
      await db.doc(`users/${uid}/movies/${index + 1}`).set(copy);
      for (const n of [1, 2]) {
        const id = (index + 1) * 100 + n;
        await db.doc(`users/${uid}/series/${id}`).set(copy);
        answers[id] = NOT_FOUND();
      }
    }

    const report = await renew(fakeSource(answers));

    assert.deepEqual(
      { removed: report.removed, stopped: report.stopped },
      { removed: 4, stopped: 'not-found-streak' },
    );
  });

  test('não deve somar os 404 dos filmes aos das séries', async () => {
    const ids = ['1', '2', '3', '4', '5'];
    for (const id of ids.slice(0, 3)) await addMovie(id);
    for (const id of ids.slice(3)) await addSeries(id);

    const report = await renew(fakeSource(Object.fromEntries(ids.map((id) => [id, NOT_FOUND()]))));

    assert.deepEqual({ removed: report.removed, stopped: report.stopped }, { removed: 5, stopped: null });
  });

  test('deve deixar a série renovada válida para a próxima marca do app', async () => {
    await addSeries('1396');
    await renew(fakeSource());
    const testEnv = await createTestEnvironment();

    try {
      const firestore = googleContext(testEnv, 'alice').firestore();
      await assertSucceeds(updateDoc(doc(firestore, 'users/alice/series/1396'), {
        watchlistAt: serverTimestamp(),
      }));
    } finally {
      await testEnv.cleanup();
    }
  });

  test('deve deixar o documento renovado válido para a próxima marca do app', async () => {
    await addMovie('550');
    await renew(fakeSource());
    const testEnv = await createTestEnvironment();

    try {
      const firestore = googleContext(testEnv, 'alice').firestore();
      await assertSucceeds(updateDoc(doc(firestore, 'users/alice/movies/550'), {
        watchlistAt: serverTimestamp(),
      }));
    } finally {
      await testEnv.cleanup();
    }
  });
});
