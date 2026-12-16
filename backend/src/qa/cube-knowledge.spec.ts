import { cubeDoc, CubeTestRow } from './cube-knowledge'

// S.No 24 of the site's handwritten register, as the database returns it.
const row: CubeTestRow = {
  id: 'abc',
  project_id: '4a5176c7-0f53-42cc-bbd8-1a7259648a96',
  register_no: 24,
  sample_code: 'REG-024',
  pour_location: 'Blower Room P-01, P-02',
  structure_element: 'Pile',
  grade: 'M30',
  fck_required_mpa: '30.00',
  cast_date: new Date(2026, 8, 15),
  test_7d_date: '2026-09-22',
  break_7d_date: '2026-09-22',
  load_7d_1_kn: '510.00', load_7d_2_kn: '530.00', load_7d_3_kn: '500.00',
  weight_7d_1_g: '8240.0', weight_7d_2_g: '8192.0', weight_7d_3_g: '8224.0',
  avg_strength_7d_mpa: '22.82',
  predicted_28d_mpa: '34.60',
  status_7d: 'ON_TRACK',
  test_28d_date: '2026-10-13',
  break_28d_date: '2026-10-13',
  load_28d_1_kn: '790.00', load_28d_2_kn: '810.00', load_28d_3_kn: '760.00',
  weight_28d_1_g: '8321.0', weight_28d_2_g: '8290.0', weight_28d_3_g: '8271.0',
  avg_strength_28d_mpa: '34.96',
  status_28d: 'PASSED',
  overall_status: 'COMPLETED_PASSED',
  signed_kipl_7d: true, signed_ueed_7d: false, signed_kipl_28d: true, signed_ueed_28d: false,
  remarks: null,
}

describe('cubeDoc', () => {
  it('writes the register line cube by cube, as the book has it', () => {
    const d = cubeDoc(row)
    expect(d.sourceId).toBe('cube_abc')
    expect(d.sourceType).toBe('cube_test')
    expect(d.projectId).toBe(row.project_id)
    expect(d.sourceName).toBe('Cube register S.No 24: M30 Blower Room P-01, P-02 (cast 2026-09-15)')
    expect(d.text).toContain('S.No 24')
    expect(d.text).toContain('7-day test on 22 Sep 2026 (age 7 days)')
    expect(d.text).toContain('Cube 1: weight 8240 g, density 2.441 g/cm³, failure load 510 kN, compressive strength 22.67 N/mm²')
    expect(d.text).toContain('28-day test on 13 Oct 2026 (age 28 days)')
    expect(d.text).toContain('Cube 2: weight 8290 g, density 2.456 g/cm³, failure load 810 kN, compressive strength 36.00 N/mm²')
    expect(d.text).toContain('Average compressive strength 34.96 N/mm²; status PASSED')
    expect(d.text).toContain('Signed by KIPL; UEED has not countersigned.')
    // The prediction is beside the point once the 28-day cubes are crushed
    expect(d.text).not.toContain('Predicted')
  })

  it('says what is still due, and gives the prediction while it is', () => {
    const d = cubeDoc({
      ...row, register_no: null, break_28d_date: null, load_28d_1_kn: null, load_28d_2_kn: null, load_28d_3_kn: null,
      weight_28d_1_g: null, weight_28d_2_g: null, weight_28d_3_g: null, avg_strength_28d_mpa: null, status_28d: 'PENDING',
      weight_7d_1_g: null, weight_7d_2_g: null, weight_7d_3_g: null,
    })
    expect(d.text).toContain('sample REG-024')
    expect(d.text).toContain('Cube 1: failure load 510 kN, compressive strength 22.67 N/mm²')
    expect(d.text).toContain('Predicted 28-day strength from the 7-day result: 34.60 N/mm²')
    expect(d.text).toContain('28-day test: due 13 Oct 2026, not yet tested.')
  })
})
