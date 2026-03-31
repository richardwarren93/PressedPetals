import { useState, useEffect } from 'react';
import { subscribe, getState } from '../services/store';

export function useStore() {
  const [state, setState] = useState(getState);

  useEffect(() => {
    // subscribe returns an unsubscribe function
    return subscribe(() => setState(getState()));
  }, []);

  return state;
}
