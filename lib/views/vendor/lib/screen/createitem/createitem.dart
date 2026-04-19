import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/vendordetails/widget/headerdetails.dart';

class Createitem extends StatefulWidget {
  const Createitem({super.key});

  @override
  State<Createitem> createState() => _CreateitemState();
}

class _CreateitemState extends State<Createitem> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF4F5F4),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          headerdetails(context, title: 'Create Items'),
          Container(
            height: 77.h,
            width: 402.w,
            color: Colors.white,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(width: 10.w),
                    Container(
                      height: 37.h,
                      width: 377.w,
                      child: Row(
                        children: [
                          SizedBox(
                            height: 37.h,
                            width: 360.w,
                            child: Text(
                              'List of all your Purchase',
                              style: TextStyle(
                                color: Color(0xFF080808),
                                fontWeight: FontWeight.w400,
                                fontSize: 12.sp,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 16.w,
                            height: 16.h,
                            child: Image(
                              image: AssetImage('asset/image/menu.png'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      height: 28.h,
                      width: 249.w,
                      color: Colors.white,
                      child: Row(
                        children: [
                          SizedBox(width: 10.w),
                          Container(
                            height: 28.h,
                            width: 85.w,
                            child: Center(child: Text('Stock')),
                            decoration: BoxDecoration(
                              color: Color(0xFFF3F3F3),
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Container(
                            height: 28.h,
                            width: 71.w,
                            child: Center(child: Text('In Stock')),
                            decoration: BoxDecoration(
                              color: Color(0xFFF3F3F3),
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Container(
                            height: 28.h,
                            width: 77.w,
                            child: Center(child: Text('No Stock')),
                            decoration: BoxDecoration(
                              color: Color(0xFFF3F3F3),
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemBuilder: (context, index) {
                return Container(
                  height: 592.h,
                  width: 380.w,
                  child: Column(
                    children: [
                      Container(
                        height: 92.h,
                        width: 380.w,
                        color: Colors.white,
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 25.0),
                              child: Container(
                                height: 37.h,
                                width: 30.w,
                                margin: EdgeInsets.all(10.w),
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: AssetImage(
                                      'asset/image/itemimage.png',
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 72.h,
                              width: 320.w,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    height: 40.h,
                                    width: 320.w,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            SizedBox(
                                              height: 40.h,
                                              width: 100.w,
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Sample Items',
                                                    style: TextStyle(
                                                      fontSize: 12.sp,
                                                      color: Colors.black,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                  Text(
                                                    'Item Description',
                                                    style: TextStyle(
                                                      fontSize: 10.sp,
                                                      color: Color(0xFF64748B),
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Spacer(),
                                            SizedBox(
                                              height: 40.h,
                                              width: 39.w,
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    '55.0',
                                                    style: TextStyle(
                                                      fontSize: 12.sp,
                                                      color: Colors.black,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                  Text(
                                                    'PCS',
                                                    style: TextStyle(
                                                      fontSize: 10.sp,
                                                      color: Color(0xFF64748B),
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    height: 24.h,
                                    width: 320.w,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          height: 18.h,
                                          width: 288.w,
                                          child: Text(
                                            'Purchase Price : ₹ 500',
                                            style: TextStyle(
                                              fontSize: 10.sp,
                                              color: Color(0xFF64748B),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: 24.h,
                                          width: 24.w,
                                          child: Image(
                                            image: AssetImage(
                                              'asset/image/filter_icon.png',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
