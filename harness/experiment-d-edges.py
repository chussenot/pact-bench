import json,statistics as st,sys,glob,os
R=sys.argv[1] if len(sys.argv)>1 else 'runs'
edges=[]
for d in sorted(glob.glob(R+'/pb-d[01][0-9]')):
    run=os.path.basename(d)
    if run=='pb-d00': continue
    f=json.load(open(d+'/friction.json'))
    arms={k[4:]:v for k,v in f['context_in_force'].items() if k.startswith('arm.')}
    beads={b['bead']:b for b in f['plan']['beads']}
    tok={}
    for ag,a in f['tokens']['by_agent'].items():
        v=a.get('output_tokens', a.get('output')); tok[ag]=v['value'] if isinstance(v,dict) else v
    for h in f['plan']['handoffs']:
        s,t=h['from_bead'],h['to_bead']; b=beads[t]
        edges.append(dict(run=run,edge=s+'>'+t[3:],arm=arms[s],form=h['form'],fields=len(h['fields']),
            first=(b['outcome']=='verified-merged' and b['merge_count']==1),span=b.get('span_secs'),
            rtok=tok.get(t),stok=tok.get(s),read=h.get('sent_to_read_secs'),act=h.get('sent_to_first_activity_secs')))
def stat(v):
    v=[x for x in v]
    if any(x is None for x in v) or not v: return 'unknown (%d of %d known)'%(sum(x is not None for x in v),len(v))
    return '%g (%g–%g)'%(st.median(v),min(v),max(v))
for arm in ('free','structured'):
    e=[x for x in edges if x['arm']==arm]
    print(arm,'n=%d'%len(e),'first-try %d'%sum(x['first'] for x in e),'form ok %d'%sum((x['form']=='structured')==(arm=='structured') for x in e),
      'fields',sorted(set(x['fields'] for x in e)),'| span',stat([x['span'] for x in e]),'| recv tok',stat([x['rtok'] for x in e]),
      '| sender tok',stat([x['stok'] for x in e]),'| read',stat([x['read'] for x in e]),'| act',stat([x['act'] for x in e]))
print('--- per edge')
for ed in sorted(set(x['edge'] for x in edges)):
    for arm in ('free','structured'):
        e=[x for x in edges if x['edge']==ed and x['arm']==arm]
        print(ed,arm,len(e),'span',stat([x['span'] for x in e]),'rtok',stat([x['rtok'] for x in e]),'stok',stat([x['stok'] for x in e]))
