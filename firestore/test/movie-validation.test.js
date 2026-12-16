import { after, before, beforeEach, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  deleteField,
  doc,
  serverTimestamp,
  setDoc,
  updateDoc,
} from 'firebase/firestore';
import {
  MOVIE_ID,
  OWNER_UID,
  createTestEnvironment,
  describeShelf,
  googleContext,
  validMovie,
} from './environment.js';

// Formato do documento da decisão 013.
describeShelf('validação do documento do filme', (shelf) => {
  let testEnv;

  before(async () => {
    testEnv = await createTestEnvironment();
  });

  beforeEach(async () => {
    await testEnv.clearFirestore();
  });

  after(async () => {
    await testEnv.cleanup();
  });

  function movieRef(movieId) {
    const db = googleContext(testEnv, OWNER_UID).firestore();
    return doc(db, 'users', OWNER_UID, shelf, movieId);
  }

  function without(movie, key) {
    const { [key]: _, ...rest } = movie;
    return rest;
  }

  test('deve negar um movieId que não é número', async () => {
    await assertFails(setDoc(movieRef('abc'), validMovie()));
  });

  test('deve negar um movieId com zero à esquerda', async () => {
    await assertFails(setDoc(movieRef('0550'), validMovie()));
  });

  test('deve negar um movieId com mais de 10 dígitos', async () => {
    await assertFails(setDoc(movieRef('12345678901'), validMovie()));
  });

  test('deve aceitar um filme com uma marca e a cópia do TMDB', async () => {
    await assertSucceeds(setDoc(movieRef(MOVIE_ID), validMovie()));
  });

  test('deve aceitar um filme com as três marcas', async () => {
    const movie = {
      ...validMovie(),
      watchlistAt: serverTimestamp(),
      favoriteAt: serverTimestamp(),
    };

    await assertSucceeds(setDoc(movieRef(MOVIE_ID), movie));
  });

  test('deve aceitar um filme sem posterPath', async () => {
    const movie = without(validMovie(), 'posterPath');

    await assertSucceeds(setDoc(movieRef(MOVIE_ID), movie));
  });

  test('deve negar um filme sem nenhuma marca', async () => {
    const movie = without(validMovie(), 'watchedAt');

    await assertFails(setDoc(movieRef(MOVIE_ID), movie));
  });

  test('deve negar o formato antigo com bools', async () => {
    const movie = { watched: true, watchlist: false, favorite: false };

    await assertFails(setDoc(movieRef(MOVIE_ID), movie));
  });

  test('deve negar uma chave fora da lista permitida', async () => {
    const movie = { ...validMovie(), extra: 'x' };

    await assertFails(setDoc(movieRef(MOVIE_ID), movie));
  });

  test('deve negar um filme sem title', async () => {
    const movie = without(validMovie(), 'title');

    await assertFails(setDoc(movieRef(MOVIE_ID), movie));
  });

  test('deve negar um filme sem cachedAt', async () => {
    const movie = without(validMovie(), 'cachedAt');

    await assertFails(setDoc(movieRef(MOVIE_ID), movie));
  });

  test('deve negar title que não é texto', async () => {
    const movie = { ...validMovie(), title: 42 };

    await assertFails(setDoc(movieRef(MOVIE_ID), movie));
  });

  test('deve negar posterPath que não é texto', async () => {
    const movie = { ...validMovie(), posterPath: null };

    await assertFails(setDoc(movieRef(MOVIE_ID), movie));
  });

  test('deve negar watchedAt que não é data', async () => {
    const movie = { ...validMovie(), watchedAt: true };

    await assertFails(setDoc(movieRef(MOVIE_ID), movie));
  });

  test('deve negar cachedAt que não é data', async () => {
    const movie = { ...validMovie(), cachedAt: 'ontem' };

    await assertFails(setDoc(movieRef(MOVIE_ID), movie));
  });

  test('deve deixar acrescentar uma marca', async () => {
    await setDoc(movieRef(MOVIE_ID), validMovie());

    await assertSucceeds(
      updateDoc(movieRef(MOVIE_ID), { favoriteAt: serverTimestamp() }),
    );
  });

  test('deve deixar tirar uma marca quando sobra outra', async () => {
    const movie = { ...validMovie(), favoriteAt: serverTimestamp() };
    await setDoc(movieRef(MOVIE_ID), movie);

    await assertSucceeds(
      updateDoc(movieRef(MOVIE_ID), { favoriteAt: deleteField() }),
    );
  });

  test('deve negar tirar a última marca, que apaga o documento', async () => {
    await setDoc(movieRef(MOVIE_ID), validMovie());

    await assertFails(
      updateDoc(movieRef(MOVIE_ID), { watchedAt: deleteField() }),
    );
  });

  test('deve negar uma atualização que acrescenta chave fora da lista', async () => {
    await setDoc(movieRef(MOVIE_ID), validMovie());

    await assertFails(updateDoc(movieRef(MOVIE_ID), { extra: 'x' }));
  });

  test('deve negar uma atualização que remove o title', async () => {
    await setDoc(movieRef(MOVIE_ID), validMovie());

    await assertFails(updateDoc(movieRef(MOVIE_ID), { title: deleteField() }));
  });

  test('deve negar uma atualização com tipo errado', async () => {
    await setDoc(movieRef(MOVIE_ID), validMovie());

    await assertFails(updateDoc(movieRef(MOVIE_ID), { favoriteAt: 'x' }));
  });

  test('deve aceitar um title com 300 caracteres', async () => {
    const movie = { ...validMovie(), title: 'a'.repeat(300) };

    await assertSucceeds(setDoc(movieRef(MOVIE_ID), movie));
  });

  // O size() das regras conta unidades UTF-16, como o String.length do
  // Dart: 'é' vale 1, e um emoji fora do BMP vale 2. O domínio corta o title
  // em 300 unidades sem partir um emoji ao meio.
  test('deve aceitar um title com 300 caracteres acentuados', async () => {
    const movie = { ...validMovie(), title: 'é'.repeat(300) };

    await assertSucceeds(setDoc(movieRef(MOVIE_ID), movie));
  });

  test('deve aceitar um title com 150 emojis', async () => {
    const movie = { ...validMovie(), title: '🎬'.repeat(150) };

    await assertSucceeds(setDoc(movieRef(MOVIE_ID), movie));
  });

  test('deve negar um title com 151 emojis', async () => {
    const movie = { ...validMovie(), title: '🎬'.repeat(151) };

    await assertFails(setDoc(movieRef(MOVIE_ID), movie));
  });

  test('deve negar um title com mais de 300 caracteres', async () => {
    const movie = { ...validMovie(), title: 'a'.repeat(301) };

    await assertFails(setDoc(movieRef(MOVIE_ID), movie));
  });

  test('deve negar um title só com espaços', async () => {
    const movie = { ...validMovie(), title: '   ' };

    await assertFails(setDoc(movieRef(MOVIE_ID), movie));
  });

  test('deve negar um title vazio', async () => {
    const movie = { ...validMovie(), title: '' };

    await assertFails(setDoc(movieRef(MOVIE_ID), movie));
  });

  for (const posterPath of ['/a1_B-c.png', '/' + 'a'.repeat(64) + '.jpg']) {
    test(`deve aceitar o posterPath ${posterPath.slice(0, 12)}`, async () => {
      const movie = { ...validMovie(), posterPath };

      await assertSucceeds(setDoc(movieRef(MOVIE_ID), movie));
    });
  }

  for (const posterPath of [
    'sem-barra.jpg',
    '/../segredo.jpg',
    '/a.svg',
    '/a.jpg?x=1',
    'https://example.com/a.jpg',
    '/' + 'a'.repeat(65) + '.jpg',
  ]) {
    test(`deve negar o posterPath ${posterPath.slice(0, 20)}`, async () => {
      const movie = { ...validMovie(), posterPath };

      await assertFails(setDoc(movieRef(MOVIE_ID), movie));
    });
  }
});
