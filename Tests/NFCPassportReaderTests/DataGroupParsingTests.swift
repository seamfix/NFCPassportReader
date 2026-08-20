//
//  DataGroupParsingTests.swift
//  
//
//  Created by Andy Qua on 15/06/2019.
//

import Foundation
import XCTest
import OpenSSL

@testable import NFCPassportReader


final class DataGroupParsingTests: XCTestCase {
    func testDatagroup1Parsing() {
        
        // Random generated test MRZ
        let mrz = "P<GBRTHATCHER<<BOB<<<<<<<<<<<<<<<<<<<<<<<<<<7125143269GBR3906022M1601013<<<<<<<<<<<<<<08"
        let mrzBin = [UInt8](mrz.data(using: .utf8)!)
        let tag = try! [0x5F,0x1F] +  toAsn1Length(mrzBin.count) + mrzBin
        let dg1 = try! [0x61] + toAsn1Length(tag.count) + tag
        
        let dgp = DataGroupParser()
        XCTAssertNoThrow(try dgp.parseDG(data: dg1)) { dg in
            XCTAssertNotNil(dg)
            XCTAssertTrue( dg is DataGroup1 )
        }
    }
    
    // The previous fixtures stopped at the image header with no image body, which the
    // current extractFaceImageData rejects because it scans for the image end marker.
    // These carry a complete 8x8 image so the record parses and the portrait decodes.

    func testDatagroup2ParsingJPEG2000Codestream() throws {
        let dg2 = hexRepToBin("7582010E7F618201090201017F60820101A1128002010081010282010087020101880200085F2E81E946414300303130000000000000010000000000000000000000000000000000000000000100080008000000000000FF4FFF51002F000000000008000000080000000000000000000000080000000800000000000000000003070101070101070101FF52000C00000001000304040001FF5C000D4040484850484850484850FF640025000143726561746564206279204F70656E4A5045472076657273696F6E20322E352E33FF90000A0000000000420001FF93C7D404082FC7D404082F80CFC008045FA7E004045F80C7DA06000D0209A3ED03000B3D8680C3EA0300221A15A1F50180037FEB80FFD9")

        let parsed = try DataGroupParser().parseDG(data: dg2)
        let dg = try XCTUnwrap(parsed as? DataGroup2)
        XCTAssertEqual(dg.imageWidth, 8)
        XCTAssertEqual(dg.imageHeight, 8)
        XCTAssertFalse(dg.imageData.isEmpty)
        XCTAssertEqual(Array(dg.imageData.prefix(4)), [0xFF, 0x4F, 0xFF, 0x51])
        XCTAssertNotNil(dg.getImage())
    }

    func testDatagroup2ParsingJPEG2000Container() throws {
        let dg2 = hexRepToBin("758201647F6182015F0201017F60820157A1128002010081010282010087020101880200085F2E82013E464143003031300000000000000100000000000000000000000000000000000000000001000800080000000000000000000C6A5020200D0A870A00000014667479706A703220000000006A7032200000002D6A703268000000166968647200000008000000080003070700000000000F636F6C7201000000000010000000C36A703263FF4FFF51002F000000000008000000080000000000000000000000080000000800000000000000000003070101070101070101FF52000C00000001000304040001FF5C000D4040484850484850484850FF640025000143726561746564206279204F70656E4A5045472076657273696F6E20322E352E33FF90000A0000000000420001FF93C7D404082FC7D404082F80CFC008045FA7E004045F80C7DA06000D0209A3ED03000B3D8680C3EA0300221A15A1F50180037FEB80FFD9")

        let parsed = try DataGroupParser().parseDG(data: dg2)
        let dg = try XCTUnwrap(parsed as? DataGroup2)
        XCTAssertEqual(Array(dg.imageData.prefix(4)), [0x00, 0x00, 0x00, 0x0C])
        XCTAssertNotNil(dg.getImage())
    }

    func testDatagroup2ParsingJPEG() throws {
        let dg2 = hexRepToBin("758202E07F618202DB0201017F608202D3A1128002010081010282010087020101880200085F2E8202BA46414300303130000000000000010000000000000000000000000000000000000000000000080008000000000000FFD8FFE000104A46494600010100000100010000FFDB004300080606070605080707070909080A0C140D0C0B0B0C1912130F141D1A1F1E1D1A1C1C20242E2720222C231C1C2837292C30313434341F27393D38323C2E333432FFDB0043010909090C0B0C180D0D1832211C213232323232323232323232323232323232323232323232323232323232323232323232323232323232323232323232323232FFC00011080008000803012200021101031101FFC4001F0000010501010101010100000000000000000102030405060708090A0BFFC400B5100002010303020403050504040000017D01020300041105122131410613516107227114328191A1082342B1C11552D1F02433627282090A161718191A25262728292A3435363738393A434445464748494A535455565758595A636465666768696A737475767778797A838485868788898A92939495969798999AA2A3A4A5A6A7A8A9AAB2B3B4B5B6B7B8B9BAC2C3C4C5C6C7C8C9CAD2D3D4D5D6D7D8D9DAE1E2E3E4E5E6E7E8E9EAF1F2F3F4F5F6F7F8F9FAFFC4001F0100030101010101010101010000000000000102030405060708090A0BFFC400B51100020102040403040705040400010277000102031104052131061241510761711322328108144291A1B1C109233352F0156272D10A162434E125F11718191A262728292A35363738393A434445464748494A535455565758595A636465666768696A737475767778797A82838485868788898A92939495969798999AA2A3A4A5A6A7A8A9AAB2B3B4B5B6B7B8B9BAC2C3C4C5C6C7C8C9CAD2D3D4D5D6D7D8D9DAE2E3E4E5E6E7E8E9EAF2F3F4F5F6F7F8F9FAFFDA000C03010002110311003F00A3A1781BEEFEEBF4A28A2B831598E23DA3D4DB22CDB15F538FBC7FFFD9")

        let parsed = try DataGroupParser().parseDG(data: dg2)
        let dg = try XCTUnwrap(parsed as? DataGroup2)
        XCTAssertEqual(dg.imageWidth, 8)
        XCTAssertEqual(dg.imageHeight, 8)
        XCTAssertEqual(Array(dg.imageData.prefix(2)), [0xFF, 0xD8])
        XCTAssertNotNil(dg.getImage())
    }

    func testDatagroup7ParsingJPEG() {
        
        // This is a cut down version of the DG7 record. It contains everything up to the end of the image header - no actuall image data as its way too big to include here
        // I've also adjusted the record lengths accordingly
        
        let dg7 = hexRepToBin("678220060201015F4300")
        let dgp = DataGroupParser()
        XCTAssertNoThrow(try dgp.parseDG(data: dg7)) { dg in
            XCTAssertNotNil(dg)
            XCTAssertTrue( dg is DataGroup7 )
        }
    }

    func testDatagroup11Parsing() {
        
        // This is a cut down version of the DG7 record. It contains everything up to the end of the image header - no actuall image data as its way too big to include here
        // I've also adjusted the record lengths accordingly
        
        let dg11Val = hexRepToBin("6B305C065F0E5F2B5F115F0E0C546573743C3C5465737465725F2B0831393730313230315F110B4E6F727468616D70746F6E")
        let dgp = DataGroupParser()
        
        XCTAssertNoThrow(try dgp.parseDG(data: dg11Val)) { dg in
            XCTAssertNotNil(dg)
            XCTAssertTrue( dg is DataGroup11 )

            let dg11 = dg as! DataGroup11
            XCTAssertEqual(dg11.fullName, "Test<<Tester")
            XCTAssertEqual(dg11.dateOfBirth, "19701201")
            XCTAssertEqual(dg11.placeOfBirth, "Northampton")
        }
    }

    func testDatagroup12Parsing() {
        
        // This is a cut down version of the DG7 record. It contains everything up to the end of the image header - no actuall image data as its way too big to include here
        // I've also adjusted the record lengths accordingly
        
        let dg12Val = hexRepToBin("6C1A5C045F265F195F260832303138303332365F1906544553544552")
        let dgp = DataGroupParser()
        
        XCTAssertNoThrow(try dgp.parseDG(data: dg12Val)) { dg in
            XCTAssertNotNil(dg)
            XCTAssertTrue( dg is DataGroup12 )

            let dg12 = dg as! DataGroup12
            XCTAssertEqual(dg12.issuingAuthority, "TESTER")
            XCTAssertEqual(dg12.dateOfIssue, "20180326")
        }
    }

    func testDatagroup15Parsing() {
        
        // This is a cut down version of the DG7 record. It contains everything up to the end of the image header - no actuall image data as its way too big to include here
        // I've also adjusted the record lengths accordingly
        
        let dg15Val = hexRepToBin("6F820137308201333081EC06072A8648CE3D02013081E0020101302C06072A8648CE3D0101022100A9FB57DBA1EEA9BC3E660A909D838D726E3BF623D52620282013481D1F6E5377304404207D5A0975FC2C3057EEF67530417AFFE7FB8055C126DC5C6CE94A4B44F330B5D9042026DC5C6CE94A4B44F330B5D9BBD77CBF958416295CF7E1CE6BCCDC18FF8C07B60441048BD2AEB9CB7E57CB2C4B482FFC81B7AFB9DE27E1E3BD23C23A4453BD9ACE3262547EF835C3DAC4FD97F8461A14611DC9C27745132DED8E545C1D54C72F046997022100A9FB57DBA1EEA9BC3E660A909D838D718C397AA3B561A6F7901E0E82974856A7020101034200049BD24313046EB43CC4652B6FC1AA00E76B5405F4E7016521E95BE53B9C5BAE5A1410F12CF3AE23F886EFCEDE89F7C63AD9CA9E5C6C05DE902DB70F2EB2341F9D")
        let dgp = DataGroupParser()
        
        XCTAssertNoThrow(try dgp.parseDG(data: dg15Val)) { dg in
            XCTAssertNotNil(dg)
            XCTAssertTrue( dg is DataGroup15 )

            let dg15 = dg as? DataGroup15
            XCTAssertTrue( dg15?.ecdsaPublicKey != nil || dg15?.rsaPublicKey != nil )
        }
    }


    func testCOMDatagroupParsing() {
        let com = hexRepToBin("601A5F0104303130375F36063034303030305C08617563676B6C6E6F")
        let dgp = DataGroupParser()
        XCTAssertNoThrow(try dgp.parseDG(data: com)) { dg in
            XCTAssertNotNil(dg)
            XCTAssertTrue( dg is COM )
            guard let com = dg as? COM else { XCTFail(); return }
            
            // Version should be 0x30313037 or [0x30, 0x31, 0x30, 0x37]
            XCTAssertEqual( com.version, "1.7")
            
            // Unicode version should be 0x303430303030 or [0x30, 0x34, 0x30, 0x30, 0x30, 0x30]
            XCTAssertEqual( com.unicodeVersion, "4.0.0")
            
            // Datagroups present are COM, DG1, DG2, DG3, DG7, DG11, DG12, DG14, DG15
            XCTAssertEqual( com.dataGroupsPresent,["DG1", "DG2", "DG3", "DG7", "DG11", "DG12", "DG14", "DG15"])

        }
    }

    func testItShouldThrowAnErrorWhenActualTagDoesNotMatchExpectedTag() throws {
        let sut = try DataGroup([1, 2])
        let expected = 1
        let actual = 2

        XCTAssertThrowsError(try sut.verifyTag(actual, equals: expected)) { error in
            XCTAssertEqual("InvalidResponse in Unknown. Expected: 01 Actual: 02", error.localizedDescription)
        }
    }

    func testItShouldNotThrowAnErrorWhenActualTagMatchesExpectedTag() throws {
        let sut = try DataGroup([1, 2])
        let expected = 1
        let actual = 1

        XCTAssertNoThrow(try sut.verifyTag(actual, equals: expected))
    }

    func testItShouldThrowAnErrorWhenActualTagIsNotAnExpectedTag() throws {
        let sut = try DataGroup([1, 2])
        let expected = [1, 3]
        let actual = 2

        XCTAssertThrowsError(try sut.verifyTag(actual, oneOf: expected)) { error in
            XCTAssertEqual("InvalidResponse in Unknown. Expected: 01 Actual: 02", error.localizedDescription)
        }
    }

    func testItShouldNotThrowAnErrorWhenActualTagIsAnExpectedTag() throws {
        let sut = try DataGroup([1, 2])
        let expected = [1, 3]
        let actual = 3

        XCTAssertNoThrow(try sut.verifyTag(actual, oneOf: expected))
    }

    static var allTests = [
        ("testDatagroup1Parsing", testDatagroup1Parsing),
        ("testDatagroup2ParsingJPEG2000Codestream", testDatagroup2ParsingJPEG2000Codestream),
        ("testDatagroup2ParsingJPEG2000Container", testDatagroup2ParsingJPEG2000Container),
        ("testDatagroup2ParsingJPEG", testDatagroup2ParsingJPEG),
        ("testCOMDatagroupParsing", testCOMDatagroupParsing),
    ]
    
}
