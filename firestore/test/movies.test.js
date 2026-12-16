import assert from 'node:assert/strict';
import { after, before, beforeEach, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  collection,
  collectionGroup,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  limit,
  orderBy,
  query,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
} from 'firebase/firestore';
import {
  MOVIE_ID,
  OTHER_UID,
  OWNER_UID,
  createTestEnvironment,
  describeShelf,
  googleContext,
  validMovie,
} from './environment.js';

describeShelf('acesso do dono', (shelf) => {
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

  function ownerDb() {
    return googleContext(testEnv, OWNER_UID).firestore();
  }

  function ownerMovie(db) {
    return doc(db, 'users', OWNER_UID, shelf, MOVIE_ID);
  }

  test('deve deixar o dono gravar o próprio título', async () => {
    await assertSucceeds(setDoc(ownerMovie(ownerDb()), validMovie()));
  });

  test('deve deixar o dono ler o próprio título', async () => {
    await assertSucceeds(getDoc(ownerMovie(ownerDb())));
  });

  test('deve deixar o dono apagar o próprio título', async () => {
    const db = ownerDb();
    await setDoc(ownerMovie(db), validMovie());

    await assertSucceeds(deleteDoc(ownerMovie(db)));
  });

  test('deve negar a leitura sem login', async () => {
    const db = testEnv.unauthenticatedContext().firestore();

    await assertFails(getDoc(ownerMovie(db)));
  });

  test('deve negar a escrita sem login', async () => {
    const db = testEnv.unauthenticatedContext().firestore();

    await assertFails(setDoc(ownerMovie(db), validMovie()));
  });

  test('deve negar a leitura do documento de outro usuário', async () => {
    const db = googleContext(testEnv, OTHER_UID).firestore();

    await assertFails(getDoc(ownerMovie(db)));
  });

  test('deve negar a escrita no título de outro usuário', async () => {
    const db = googleContext(testEnv, OTHER_UID).firestore();

    await assertFails(setDoc(ownerMovie(db), validMovie()));
  });

  test('deve negar a consulta collectionGroup', async () => {
    await assertFails(getDocs(collectionGroup(ownerDb(), shelf)));
  });

  async function seedOwnerMovie() {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await setDoc(ownerMovie(context.firestore()), validMovie());
    });
  }

  function ownerMovies(db) {
    return collection(db, 'users', OWNER_UID, shelf);
  }

  test('deve deixar o dono listar os próprios títulos', async () => {
    await assertSucceeds(getDocs(ownerMovies(ownerDb())));
  });

  // A consulta de cada aba da Estante (sessão 023).
  function shelfTab(db) {
    return query(ownerMovies(db), orderBy('watchedAt', 'desc'), limit(20));
  }

  test('deve deixar o dono consultar uma aba da Estante', async () => {
    await assertSucceeds(getDocs(shelfTab(ownerDb())));
  });

  test('deve negar a aba da Estante de outro usuário', async () => {
    const db = googleContext(testEnv, OTHER_UID).firestore();

    await assertFails(getDocs(shelfTab(db)));
  });

  test('deve deixar fora da aba o título sem a marca da aba', async () => {
    const db = ownerDb();
    await setDoc(doc(ownerMovies(db), '13'), validMovie());
    const favoriteOnly = { ...validMovie(), favoriteAt: serverTimestamp() };
    delete favoriteOnly.watchedAt;
    await setDoc(doc(ownerMovies(db), '550'), favoriteOnly);

    const result = await getDocs(shelfTab(db));

    assert.deepEqual(result.docs.map((d) => d.id), ['13']);
  });

  test('deve negar a listagem dos títulos de outro usuário', async () => {
    const db = googleContext(testEnv, OTHER_UID).firestore();

    await assertFails(getDocs(ownerMovies(db)));
  });

  test('deve negar a listagem sem login', async () => {
    const db = testEnv.unauthenticatedContext().firestore();

    await assertFails(getDocs(ownerMovies(db)));
  });

  test('deve negar a consulta filtrada nos títulos de outro usuário', async () => {
    const db = googleContext(testEnv, OTHER_UID).firestore();
    const favorites = query(ownerMovies(db), where('favoriteAt', '!=', null));

    await assertFails(getDocs(favorites));
  });

  test('deve negar a exclusão do documento de outro usuário', async () => {
    await seedOwnerMovie();
    const db = googleContext(testEnv, OTHER_UID).firestore();

    await assertFails(deleteDoc(ownerMovie(db)));
  });

  test('deve negar a exclusão sem login', async () => {
    await seedOwnerMovie();
    const db = testEnv.unauthenticatedContext().firestore();

    await assertFails(deleteDoc(ownerMovie(db)));
  });

  test('deve negar a atualização do documento de outro usuário', async () => {
    await seedOwnerMovie();
    const db = googleContext(testEnv, OTHER_UID).firestore();

    await assertFails(updateDoc(ownerMovie(db), { favoriteAt: serverTimestamp() }));
  });

  test('deve negar a atualização sem login', async () => {
    await seedOwnerMovie();
    const db = testEnv.unauthenticatedContext().firestore();

    await assertFails(updateDoc(ownerMovie(db), { favoriteAt: serverTimestamp() }));
  });

  test('deve negar a consulta collectionGroup sem login', async () => {
    const db = testEnv.unauthenticatedContext().firestore();

    await assertFails(getDocs(collectionGroup(db, shelf)));
  });

  function ownerDbSignedInWith(provider) {
    return testEnv
      .authenticatedContext(OWNER_UID, {
        firebase: { sign_in_provider: provider },
      })
      .firestore();
  }

  test('deve negar a escrita do dono entrando como anônimo', async () => {
    const db = ownerDbSignedInWith('anonymous');

    await assertFails(setDoc(ownerMovie(db), validMovie()));
  });

  test('deve negar a leitura do dono entrando com e-mail e senha', async () => {
    const db = ownerDbSignedInWith('password');

    await assertFails(getDoc(ownerMovie(db)));
  });
});
