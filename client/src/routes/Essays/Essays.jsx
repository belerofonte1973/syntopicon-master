import React, { useState, useEffect } from 'react';
import './Essays.scss';
const axios = require('axios');

const Essays = () => {
  const [topics, setTopics]   = useState([]);
  const [selected, setSelected] = useState(null);
  const [essay, setEssay]     = useState('');
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    axios.get('http://localhost:8888/v1/topics')
      .then(res => setTopics(res.data.data))
      .catch(err => console.log(err));
  }, []);

  function handleSelect(topic) {
    setSelected(topic);
    setLoading(true);
    setEssay('');
    axios.get(`http://localhost:8888/v1/topics/${topic.id}/introduction`)
      .then(res => setEssay(res.data.data.introduction || '(sem ensaio disponível)'))
      .catch(() => setEssay('(ensaio não disponível)'))
      .finally(() => setLoading(false));
  }

  return (
    <div className="essays--container">
      <aside className="essays--sidebar">
        <h2>Great Ideas</h2>
        <ul>
          {topics.map(t => (
            <li
              key={t.id}
              className={selected && selected.id === t.id ? 'active' : ''}
              onClick={() => handleSelect(t)}
            >
              {t.name}
            </li>
          ))}
        </ul>
      </aside>
      <main className="essays--content">
        {selected
          ? <>
              <h1>{selected.name}</h1>
              {loading
                ? <p className="loading">A carregar…</p>
                : <div className="essay-text">
                    {essay.split('\n\n').map((para, i) => (
                      <p key={i}>{para}</p>
                    ))}
                  </div>
              }
            </>
          : <p className="placeholder">Selecciona uma ideia à esquerda para ler o ensaio introdutório.</p>
        }
      </main>
    </div>
  );
};

export default Essays;
