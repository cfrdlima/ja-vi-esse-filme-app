import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { doc, serverTimestamp, setDoc, updateDoc } from 'firebase/firestore';
import {
  LIST_ID,
  OWNER_UID,
  createTestEnvironment,
  googleContext,
  validMovie,
} from './environment.js';

// O que a série tem de diferente do filme: as listas personalizadas ficam
// só com filmes (decisão 026). O resto roda pelo describeShelf.
describe('séries fora das listas personalizadas', () => {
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

  function seriesRef() {
    const db = googleContext(testEnv, OWNER_UID).firestore();
    return doc(db, 'users', OWNER_UID, 'series', '1399');
  }

  const lists = () => ({ [LIST_ID]: serverTimestamp() });

  // Sem isto, os testes de recusa passariam com a coleção fechada.
  test('deve aceitar a série marcada sem listas', async () => {
    await assertSucceeds(setDoc(seriesRef(), validMovie()));
  });

  test('deve negar uma série marcada com o campo lists', async () => {
    await assertFails(setDoc(seriesRef(), { ...validMovie(), lists: lists() }));
  });

  test('deve negar uma série só com o campo lists', async () => {
    const { watchedAt: _, ...copy } = validMovie();

    await assertFails(setDoc(seriesRef(), { ...copy, lists: lists() }));
  });

  test('deve negar pôr numa lista uma série já marcada', async () => {
    await setDoc(seriesRef(), validMovie());

    await assertFails(updateDoc(seriesRef(), { lists: lists() }));
  });
});
